import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../routes/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/status_pill.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  String? _formError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _formError = 'Isi email dan password terlebih dahulu.');
      return;
    }
    setState(() => _formError = null);

    final auth = context.read<AuthProvider>();
    final ok = await auth.signIn(email, password);
    if (ok && mounted) context.go(AppRoutes.home);
  }

  String get _initials {
    final name = _email.text.split('@').first.trim();
    return name.isEmpty ? '' : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final error = _formError ?? auth.error;
    final looksLikeIts = _email.text.trim().endsWith('@student.its.ac.id');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _LoginHeader(),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Masuk ke layanan Mata Kuliah Bersama',
                        style: AppTextStyles.title.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Tersedia untuk mahasiswa dari seluruh departemen ITS.',
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 14),
                      if (looksLikeIts) ...[
                        _AccountDetected(
                          initials: _initials,
                          email: _email.text.trim(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              controller: _email,
                              label: 'Email ITS',
                              hint: 'nama@student.its.ac.id',
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              enabled: !auth.loading,
                              onChanged: (_) {
                                auth.clearError();
                                setState(() => _formError = null);
                              },
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              controller: _password,
                              label: 'Password',
                              hint: 'Masukkan password',
                              obscureText: !_showPassword,
                              textInputAction: TextInputAction.done,
                              enabled: !auth.loading,
                              onChanged: (_) {
                                auth.clearError();
                                setState(() => _formError = null);
                              },
                              onSubmitted: (_) => _submit(),
                              suffix: IconButton(
                                tooltip: _showPassword
                                    ? 'Sembunyikan password'
                                    : 'Tampilkan password',
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: () => setState(
                                  () => _showPassword = !_showPassword,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        _ErrorBox(message: error),
                      ],
                      const SizedBox(height: 14),
                      AppButton(
                        label: 'Masuk ke e-SKPB',
                        loading: auth.loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InfoPill(
                            text: 'Data terenkripsi',
                            background: AppColors.validateIconTint,
                            foreground: Color(0xFF148C4F),
                          ),
                          SizedBox(width: AppSpacing.s12),
                          InfoPill(
                            text: 'Sinkron otomatis',
                            background: AppColors.quotaIconTint,
                            foreground: Color(0xFF1F6BB2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 246,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login_header.jpg', fit: BoxFit.cover),
          // Scrim sesuai Figma: rgba(0,46,59,0.78)
          const ColoredBox(color: Color(0xC7002E3B)),
          SafeArea(
            bottom: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/its_logo.png', height: 70),
                const SizedBox(height: 4),
                Text(
                  'e-SKPB',
                  style: AppTextStyles.headline.copyWith(fontSize: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sistem Kuota Mata Kuliah Bersama ITS',
                  style: AppTextStyles.body.copyWith(
                    color: const Color(0xFFB8E0E5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDetected extends StatelessWidget {
  const _AccountDetected({required this.initials, required this.email});

  final String initials;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tealTint,
        borderRadius: BorderRadius.circular(AppRadius.r14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: AppColors.primary,
            child: Text(
              initials,
              style: AppTextStyles.bodyBold.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akun akademik terdeteksi',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textStrong,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  email,
                  style: AppTextStyles.micro,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE4E4),
        borderRadius: BorderRadius.circular(AppRadius.r12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 16, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
