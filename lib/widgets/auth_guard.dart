import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Ensures the user is authenticated, pushing [LoginScreen] when needed.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;

  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
  return loggedIn ?? false;
}

/// Menangani [ApiException] dari request terautentikasi.
///
/// Status `401` berarti token sudah tidak berlaku: sesi dihapus lalu pengguna
/// diminta login ulang. Status lain ditampilkan sebagai `SnackBar` error.
Future<void> handleAuthenticatedApiError(
  BuildContext context,
  ApiException error, {
  required String failureMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  if (error.statusCode == 401) {
    await context.read<AuthState>().logout();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sesi berakhir, silakan login ulang.')),
      );
    if (!context.mounted) return;
    await ensureLoggedIn(context);
    return;
  }

  final reason = error.statusCode == 403
      ? 'akun ini tidak punya izin'
      : 'status ${error.statusCode}';
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$failureMessage ($reason).')));
}
