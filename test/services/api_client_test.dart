import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'http://test.local';

Map<String, dynamic> _experienceJson({String id = 'exp-1'}) => {
  'id': id,
  'title': 'Asisten Dosen PBP',
  'description': 'Membimbing mahasiswa.',
  'category': 'part-time',
  'thumbnail': null,
  'started_at': '2026-11-01T08:00:00Z',
  'ended_at': null,
  'is_ongoing': true,
  'star_count': 0,
  'is_starred': false,
  'starred_by_names': '',
};

void main() {
  group('ApiClient experiences', () {
    test('getExperiences hits public endpoint without token', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          captured = request;
          return http.Response(jsonEncode([_experienceJson()]), 200);
        }),
      );

      final experiences = await client.getExperiences();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), '$_baseUrl/api/v1/experiences/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(experiences, hasLength(1));
      expect(experiences.first.title, 'Asisten Dosen PBP');
      expect(experiences.first.thumbnail, '');
      expect(experiences.first.isOngoing, isTrue);
    });

    test('createExperience sends token and snake_case body', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          captured = request;
          return http.Response(jsonEncode(_experienceJson()), 201);
        }),
      );

      final created = await client.createExperience(
        Experience(
          title: 'Asisten Dosen PBP',
          description: 'Membimbing mahasiswa.',
          category: 'part-time',
          endedAt: DateTime.utc(2026, 12, 31),
        ),
        token: 'abc123',
      );

      expect(captured.method, 'POST');
      expect(captured.headers['Authorization'], 'Token abc123');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['ended_at'], '2026-12-31T00:00:00.000Z');
      expect(body.containsKey('id'), isFalse);
      expect(body.containsKey('started_at'), isFalse);
      expect(body.containsKey('is_ongoing'), isFalse);
      expect(created.id, 'exp-1');
    });

    test('deleteExperience sends DELETE to the detail URL', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          captured = request;
          return http.Response('', 204);
        }),
      );

      await client.deleteExperience('exp-1', token: 'abc123');

      expect(captured.method, 'DELETE');
      expect(captured.url.toString(), '$_baseUrl/api/v1/experiences/exp-1/');
      expect(captured.headers['Authorization'], 'Token abc123');
    });

    test('non-2xx response throws ApiException with status code', () async {
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient(
          (_) async => http.Response('{"detail":"Invalid token."}', 401),
        ),
      );

      expect(
        () => client.createExperience(
          const Experience(title: 'x', description: 'y'),
          token: 'expired',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });
}
