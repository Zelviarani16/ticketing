import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/repositories/ticket_repository.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';

// ============================================================
// CREATE TICKET PAGE - Flat Design with Dark Mode
// ============================================================
class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends ConsumerState<CreateTicketPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _priority = 'medium';
  String _category = 'Hardware';
  bool _isLoading = false;
  final List<String> _attachments = [];

  final List<String> _priorities = ['low', 'medium', 'high', 'critical'];
  final List<String> _categories = ['Hardware', 'Software', 'Network', 'Email', 'Lainnya'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
      if (image != null && mounted) {
        setState(() => _attachments.add(image.name));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto "${image.name}" berhasil ditambahkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kamera tidak dapat diakses. Coba gunakan galeri.')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null && mounted) {
        setState(() => _attachments.add(image.name));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto "${image.name}" berhasil ditambahkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Galeri tidak dapat dibuka')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.bgOffWhite;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text(
          'Buat tiket baru',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul
              _FieldLabel(label: 'Judul tiket', isDark: isDark),
              const SizedBox(height: 8),
              _FlatTextField(
                controller: _titleController,
                hint: 'Masukkan judul masalah',
                isDark: isDark,
                validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),

              // Deskripsi
              _FieldLabel(label: 'Deskripsi', isDark: isDark),
              const SizedBox(height: 8),
              _FlatTextField(
                controller: _descController,
                hint: 'Jelaskan masalah secara detail',
                maxLines: 4,
                isDark: isDark,
                validator: (v) => v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),

              // Kategori
              _FieldLabel(label: 'Kategori', isDark: isDark),
              const SizedBox(height: 8),
              _FlatDropdown(
                value: _category,
                items: _categories,
                onChanged: (v) => setState(() => _category = v!),
                isDark: isDark,
              ),
              const SizedBox(height: 20),

              // Prioritas
              _FieldLabel(label: 'Prioritas', isDark: isDark),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _priorities.map((p) {
                  final isSelected = _priority == p;
                  final color = AppTheme.getPriorityColor(p);
                  final bg = AppTheme.getPriorityBgColor(p);
                  final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;
                  final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

                  return GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? bg : surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected ? color : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        p.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? color : textMuted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Lampiran
              _FieldLabel(label: 'Lampiran (opsional)', isDark: isDark),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _AttachmentBtn(
                      icon: Icons.photo_outlined,
                      label: 'Galeri',
                      onTap: _pickFromGallery,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AttachmentBtn(
                      icon: Icons.camera_outlined,
                      label: 'Kamera',
                      onTap: _pickFromCamera,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '* Kamera hanya berfungsi di device asli',
                style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted),
              ),

              // Attachments preview
              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 16),
                ...List.generate(_attachments.length, (i) {
                  final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;
                  final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.image_outlined, size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _attachments[i],
                            style: TextStyle(fontSize: 13, color: textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _attachments.removeAt(i)),
                          child: const Icon(Icons.close, size: 16, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: 32),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                  onPressed: _isLoading
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            setState(() => _isLoading = true);
                            try {
                              final userId = ref.read(authProvider).user?.id ?? '1';
                              final token = ref.read(tokenProvider);
                              await TicketRepository().createTicket(
                                title: _titleController.text,
                                description: _descController.text,
                                priority: _priority,
                                category: _category,
                                createdBy: userId,
                                token: token,
                              );
                              ref.invalidate(ticketNotifierProvider);
                              ref.invalidate(ticketStatsProvider);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tiket berhasil dibuat')),
                                );
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            } finally {
                              if (mounted) setState(() => _isLoading = false);
                            }
                          }
                        },
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Kirim tiket', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FLAT WIDGETS
// ============================================================
class _FieldLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _FieldLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

    return Text(
      label,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
    );
  }
}

class _FlatTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final bool isDark;
  final String? Function(String?)? validator;

  const _FlatTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    required this.isDark,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(fontSize: 14, color: textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: textMuted),
        filled: true,
        fillColor: surfaceVariant,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      validator: validator,
    );
  }
}

class _FlatDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final Function(String?) onChanged;
  final bool isDark;

  const _FlatDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;
    final surface = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: surfaceVariant,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: textMuted),
          dropdownColor: surface,
          style: TextStyle(fontSize: 14, color: textPrimary),
          items: items.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _AttachmentBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _AttachmentBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;
    final borderMedium = isDark ? AppTheme.darkBorder : AppTheme.borderMedium;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderMedium, width: 0.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
