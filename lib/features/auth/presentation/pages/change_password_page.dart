import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/repositories/auth_repository.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';

// ============================================================
// CHANGE PASSWORD PAGE - Ganti Password (User Sudah Login)
// ============================================================
class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _errorMessage;
  bool _success = false;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authState = ref.read(authProvider);
      final token = authState.token;

      if (token == null) {
        throw Exception('Token tidak ditemukan, silakan login ulang');
      }

      final repository = AuthRepository();
      await repository.updatePassword(
        token: token,
        password: _newPasswordController.text,
      );

      setState(() {
        _isLoading = false;
        _success = true;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.bgOffWhite;
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.borderLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text('Ubah Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _success
              ? _buildSuccessView(textMuted)
              : _buildFormView(cardBg, textPrimary, textMuted, surfaceVariant),
        ),
      ),
    );
  }

  Widget _buildFormView(Color cardBg, Color textPrimary, Color textMuted, Color surfaceVariant) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.lock_outline_rounded, size: 48, color: AppTheme.primary),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text('Ubah Password', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textPrimary)),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Masukkan password lama dan password baru Anda.',
              style: TextStyle(color: textMuted, fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 28),

          // Password Lama
          Text('Password Lama', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _oldPasswordController,
            obscureText: _obscureOld,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: 'Masukkan password lama',
              hintStyle: TextStyle(color: textMuted),
              prefixIcon: Icon(Icons.lock_outline, color: textMuted),
              suffixIcon: IconButton(
                icon: Icon(_obscureOld ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: textMuted, size: 20),
                onPressed: () => setState(() => _obscureOld = !_obscureOld),
              ),
              filled: true,
              fillColor: cardBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.danger)),
            ),
            validator: (v) => v == null || v.isEmpty ? 'Password lama tidak boleh kosong' : null,
          ),
          const SizedBox(height: 16),

          // Password Baru
          Text('Password Baru', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _newPasswordController,
            obscureText: _obscureNew,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: 'Minimal 8 karakter',
              hintStyle: TextStyle(color: textMuted),
              prefixIcon: Icon(Icons.lock_outline, color: textMuted),
              suffixIcon: IconButton(
                icon: Icon(_obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: textMuted, size: 20),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
              filled: true,
              fillColor: cardBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.danger)),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password baru tidak boleh kosong';
              if (v.length < 8) return 'Password minimal 8 karakter';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Konfirmasi Password
          Text('Konfirmasi Password Baru', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: textPrimary)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirm,
            style: TextStyle(color: textPrimary),
            decoration: InputDecoration(
              hintText: 'Masukkan password baru lagi',
              hintStyle: TextStyle(color: textMuted),
              prefixIcon: Icon(Icons.lock_outline, color: textMuted),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: textMuted, size: 20),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              filled: true,
              fillColor: cardBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: surfaceVariant)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppTheme.danger)),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Konfirmasi password tidak boleh kosong';
              if (v != _newPasswordController.text) return 'Password tidak cocok';
              return null;
            },
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.dangerBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppTheme.danger, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_errorMessage!, style: const TextStyle(color: AppTheme.danger, fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isLoading
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                  : const Text('Simpan Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(Color textMuted) {
    return Column(
      children: [
        const SizedBox(height: 60),
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.successBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded, size: 64, color: AppTheme.success),
        ),
        const SizedBox(height: 24),
        const Text(
          'Password Berhasil Diubah!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        const SizedBox(height: 10),
        Text(
          'Password akun Anda telah berhasil diperbarui.',
          textAlign: TextAlign.center,
          style: TextStyle(color: textMuted, height: 1.5),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Kembali', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}
