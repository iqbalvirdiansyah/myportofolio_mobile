import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Formulir menambahkan pengalaman ke portofolio (hasil refactor formulir
/// Edukasi Tugas 8), dikirim ke `POST /api/v1/experiences/` dengan token.
///
/// Mengembalikan `true` lewat `Navigator.pop` bila entri berhasil dibuat,
/// supaya layar daftar bisa memuat ulang datanya.
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Batas panjang judul, mengikuti max_length pada model Django.
  static const int _maxTitleLength = 255;

  String _title = '';
  String _description = '';
  String _category = 'full-time';
  String _thumbnail = '';
  DateTime? _endedAt;
  bool _isSubmitting = false;

  // Controller untuk menampilkan tanggal terpilih di kolom tanggal.
  final _endDateController = TextEditingController();

  @override
  void dispose() {
    _endDateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _endedAt = picked;
      _endDateController.text = _formatDate(picked);
    });
  }

  void _clearEndDate() {
    setState(() {
      _endedAt = null;
      _endDateController.clear();
    });
  }

  /// Validasi teks wajib: tidak boleh kosong/hanya spasi.
  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label tidak boleh kosong!';
    }
    return null;
  }

  /// Validasi URL opsional: boleh kosong, tetapi bila diisi harus http(s).
  String? _validateOptionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      return 'Format URL tidak valid!';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final token = context.read<AuthState>().token!;
    final experience = Experience(
      title: _title.trim(),
      description: _description.trim(),
      category: _category,
      thumbnail: _thumbnail.trim(),
      endedAt: _endedAt?.toUtc(),
    );

    setState(() => _isSubmitting = true);
    try {
      final created = await context.read<ApiClient>().createExperience(
        experience,
        token: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengalaman "${created.title}" tersimpan!')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      await handleAuthenticatedApiError(
        context,
        e,
        failureMessage: 'Gagal menyimpan pengalaman',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _decoration(
    String label, {
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Experience Form',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // === Judul ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration(
                    'Judul',
                    hint: 'Contoh: Asisten Dosen PBP',
                  ),
                  maxLength: _maxTitleLength,
                  onChanged: (value) => _title = value,
                  validator: (value) => _validateRequired(value, 'Judul'),
                ),
              ),

              // === Kategori ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _decoration('Kategori'),
                  initialValue: _category,
                  items: experienceCategories.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _category = value!),
                ),
              ),

              // === Deskripsi ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration('Deskripsi'),
                  maxLines: 5,
                  onChanged: (value) => _description = value,
                  validator: (value) => _validateRequired(value, 'Deskripsi'),
                ),
              ),

              // === Thumbnail ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration(
                    'Thumbnail URL (Opsional)',
                    hint: 'https://...',
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (value) => _thumbnail = value,
                  validator: _validateOptionalUrl,
                ),
              ),

              // === Tanggal Selesai (opsional, kosong = masih berlangsung) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _endDateController,
                  readOnly: true,
                  decoration: _decoration(
                    'Tanggal Selesai (Opsional)',
                    hint: 'Kosongkan bila masih berlangsung',
                    suffixIcon: _endedAt == null
                        ? const Icon(Icons.event)
                        : IconButton(
                            tooltip: 'Hapus tanggal',
                            icon: const Icon(Icons.clear),
                            onPressed: _clearEndDate,
                          ),
                  ),
                  onTap: _pickEndDate,
                ),
              ),

              // === Tombol Simpan ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
