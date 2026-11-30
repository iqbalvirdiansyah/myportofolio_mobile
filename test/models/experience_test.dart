import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  group('Experience', () {
    test('fromJson maps snake_case keys and applies defaults', () {
      final experience = Experience.fromJson({
        'id': 'exp-1',
        'title': 'Asisten Dosen PBP',
        'description': 'Membimbing mahasiswa.',
        'category': 'part-time',
        'thumbnail': null,
        'started_at': '2026-11-01T08:00:00Z',
        'ended_at': null,
      });

      expect(experience.id, 'exp-1');
      expect(experience.categoryLabel, 'Part-Time');
      expect(experience.thumbnail, '');
      expect(experience.startedAt, DateTime.utc(2026, 11, 1, 8));
      expect(experience.endedAt, isNull);
      expect(experience.isOngoing, isFalse);
    });

    test('toJson excludes server-assigned fields', () {
      final json = Experience(
        id: 'exp-1',
        title: 'Asisten Dosen PBP',
        description: 'Membimbing mahasiswa.',
        startedAt: DateTime.utc(2026, 11, 1),
        isOngoing: true,
      ).toJson();

      expect(json.keys, [
        'title',
        'description',
        'category',
        'thumbnail',
        'ended_at',
      ]);
      expect(json['category'], 'full-time');
    });
  });
}
