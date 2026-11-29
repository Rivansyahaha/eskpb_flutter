import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/account.dart';
import '../models/profile.dart';
import '../providers/profile_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import '../utils/format.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/state_views.dart';
import '../widgets/sub_page_header.dart';

/// 18 Edit Profil: hanya nama, no. telepon, dan program studi yang bisa diubah.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nama = TextEditingController();
  final _telp = TextEditingController();
  int? _prodiId;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ProfileProvider>().load();
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _telp.dispose();
    super.dispose();
  }

  void _initFrom(Profile p) {
    if (_initialized) return;
    _initialized = true;
    _nama.text = p.nama;
    _telp.text = p.noTelp ?? '';
    _prodiId = p.programStudiId;
  }

  Future<void> _save() async {
    final provider = context.read<ProfileProvider>();
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nama = _nama.text.trim();
    final telp = _telp.text.trim();

    if (nama.isEmpty) {
      setState(() => _error = 'Nama lengkap tidak boleh kosong.');
      return;
    }
    if (telp.isNotEmpty && !RegExp(r'^[0-9+\-\s]{8,16}$').hasMatch(telp)) {
      setState(() => _error = 'Nomor telepon tidak valid.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await provider.save(
        nama: nama,
        noTelp: telp.isEmpty ? null : telp,
        programStudiId: _prodiId,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
      router.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickProdi(ProfileProvider provider) async {
    final picked = await showProdiSheet(
      context,
      options: provider.programStudi,
      selectedId: _prodiId,
    );
    if (picked != null) setState(() => _prodiId = picked);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final p = provider.profile;
    if (p != null) _initFrom(p);

    String? prodiNama;
    for (final s in provider.programStudi) {
      if (s.id == _prodiId) prodiNama = s.nama;
    }
    prodiNama ??= p?.programStudi;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const SubPageHeader(
            title: 'Edit Profil',
            subtitle: 'Informasi akun mahasiswa',
          ),
          Expanded(
            child: p == null
                ? (provider.loading
                    ? const LoadingView()
                    : ErrorView(
                        message: provider.error ?? 'Data belum tersedia.',
                        onRetry: () => provider.load(force: true),
                      ))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.tealTint,
                          borderRadius: BorderRadius.circular(AppRadius.r14),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                inisial(p.nama.isEmpty ? p.email : p.nama),
                                style: AppTextStyles.bodyBold
                                    .copyWith(color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.nama.isEmpty ? '-' : p.nama,
                                      style: AppTextStyles.bodyBold),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${p.nrp ?? '-'} • ${p.programStudi ?? '-'}',
                                    style: AppTextStyles.micro,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _nama,
                        label: 'Nama lengkap',
                        hint: 'Nama lengkap',
                        textInputAction: TextInputAction.next,
                        enabled: !_saving,
                      ),
                      const SizedBox(height: 14),
                      _LockedField(label: 'Email ITS', value: p.email),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _telp,
                        label: 'Nomor telepon',
                        hint: '0812 3456 7890',
                        keyboardType: TextInputType.phone,
                        enabled: !_saving,
                      ),
                      const SizedBox(height: 14),
                      _PickerField(
                        label: 'Program studi',
                        value: prodiNama ?? 'Pilih program studi',
                        onTap: _saving ? null : () => _pickProdi(provider),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.tealTint,
                          borderRadius: BorderRadius.circular(AppRadius.r12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Email dan NRP tidak dapat diubah dari aplikasi ini.',
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.danger)),
                      ],
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Simpan Perubahan',
                        loading: _saving,
                        onPressed: _save,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _LockedField extends StatelessWidget {
  const _LockedField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textStrong,
            )),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.tealTint,
            borderRadius: BorderRadius.circular(AppRadius.r8),
            border: Border.all(color: AppColors.green50),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(value,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge
                        .copyWith(color: AppColors.textMuted)),
              ),
              Text('Terkunci', style: AppTextStyles.captionBold),
            ],
          ),
        ),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textStrong,
            )),
        const SizedBox(height: 6),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.r8),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.r8),
            onTap: onTap,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.r8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(value, style: AppTextStyles.bodyLarge)),
                  const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 41 Pilih Departemen: bottom sheet pilihan program studi.
Future<int?> showProdiSheet(
  BuildContext context, {
  required List<ProgramStudi> options,
  required int? selectedId,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.r20)),
    ),
    builder: (ctx) {
      int? current = selectedId;
      return StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Departemen mahasiswa',
                      style: AppTextStyles.title.copyWith(fontSize: 20)),
                  const SizedBox(height: 4),
                  Text('Pilih departemen yang sesuai akunmu.',
                      style: AppTextStyles.caption),
                  const SizedBox(height: 14),
                  Flexible(
                    child: options.isEmpty
                        ? const EmptyView(
                            title: 'Daftar kosong',
                            message: 'Program studi belum tersedia.',
                          )
                        : ListView(
                            shrinkWrap: true,
                            children: [
                              for (final o in options)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: InkWell(
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.r12),
                                    onTap: () => setSheet(() => current = o.id),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: current == o.id
                                            ? AppColors.tealTint
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(
                                            AppRadius.r12),
                                        border: Border.all(
                                          color: current == o.id
                                              ? AppColors.primary
                                              : AppColors.green50,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            current == o.id
                                                ? Icons.check_circle_rounded
                                                : Icons.circle_outlined,
                                            color: current == o.id
                                                ? AppColors.primary
                                                : AppColors.green200,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(o.nama,
                                                style: AppTextStyles.bodyBold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'Terapkan pilihan',
                    onPressed:
                        current == null ? null : () => Navigator.pop(ctx, current),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
