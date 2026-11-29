import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Menampilkan seluruh field sebuah [Experience] dan aksi hapus.
class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  bool _isDeleting = false;

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  Future<void> _delete() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus pengalaman?'),
        content: Text('"${widget.experience.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await context.read<ApiClient>().deleteExperience(
        widget.experience.id!,
        token: context.read<AuthState>().token!,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengalaman berhasil dihapus.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      await handleAuthenticatedApiError(
        context,
        e,
        failureMessage: 'Gagal menghapus pengalaman',
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final experience = widget.experience;
    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        actions: [
          IconButton(
            tooltip: 'Hapus',
            onPressed: _isDeleting ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail hanya ditampilkan bila URL-nya tidak kosong.
            if (experience.thumbnail.isNotEmpty) ...[
              Image.network(
                experience.thumbnail,
                errorBuilder: (context, error, stackTrace) =>
                    const Text('Gambar tidak dapat dimuat.'),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            _Field(label: 'Kategori', value: experience.categoryLabel),
            _Field(label: 'Deskripsi', value: experience.description),
            _Field(
              label: 'Tanggal Mulai',
              value: _formatDate(experience.startedAt),
            ),
            _Field(
              label: 'Tanggal Selesai',
              value: _formatDate(experience.endedAt),
            ),
            _Field(
              label: 'Status',
              value: experience.isOngoing ? 'Masih berlangsung' : 'Selesai',
            ),
            if (experience.thumbnail.isNotEmpty)
              _Field(label: 'Thumbnail URL', value: experience.thumbnail),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
