import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pos_kasir/core/error/app_error.dart';
import 'package:pos_kasir/core/l10n/app_strings.dart';
import 'package:pos_kasir/core/network/connection_provider.dart';
import 'package:pos_kasir/core/theme/app_tokens.dart';
import 'package:pos_kasir/core/theme/theme_controller.dart';
import 'package:pos_kasir/features/auth/auth_controller.dart';
import 'package:pos_kasir/shared/shared.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _registerMode = false;
  bool _registerBusy = false;
  String? _localError;
  String? _registerSuccess;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    setState(() => _localError = null);
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localError = 'Masukkan alamat email yang valid.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _localError = 'Password wajib diisi.');
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .loginWithPassword(email, password);
  }

  Future<void> _submitRegisterEmail() async {
    setState(() {
      _localError = null;
      _registerSuccess = null;
    });
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localError = 'Masukkan alamat email yang valid.');
      return;
    }
    setState(() => _registerBusy = true);
    try {
      final msg = await ref
          .read(authControllerProvider.notifier)
          .registerWithEmail(email);
      if (mounted) {
        setState(() => _registerSuccess = msg);
      }
    } on AppError catch (e) {
      if (mounted) setState(() => _localError = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _localError = 'Gagal mengirim email verifikasi.');
      }
    } finally {
      if (mounted) setState(() => _registerBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final conn = ref.watch(connectionStatusProvider);
    final themeMode = ref.watch(themeControllerProvider);
    final c = context.appColors;
    final isOffline = conn == ConnectionStateStatus.offline;
    final displayError = _localError ?? auth.error;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Center(
              child: AppBadge(
                label: isOffline
                    ? AppStrings.statusOffline
                    : AppStrings.statusOnline,
                variant: isOffline
                    ? AppBadgeVariant.warning
                    : AppBadgeVariant.success,
                icon: isOffline ? Icons.wifi_off : Icons.wifi,
              ),
            ),
          ),
          IconButton(
            tooltip: AppStrings.themeToggleTooltip,
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            onPressed: () {
              final next = themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              ref.read(themeControllerProvider.notifier).setThemeMode(next);
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _registerMode ? 'Daftar Toko' : 'Masuk',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _registerMode
                        ? 'Masukkan email Anda untuk menerima tautan pendaftaran toko.'
                        : 'Masuk dengan email dan password akun POS Kasir Anda.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  if (isOffline) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: c.warningSoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: c.warning),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.wifi_off, size: 18, color: c.warning),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Tidak ada koneksi ke server. Pastikan backend berjalan.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(connectionStatusProvider.notifier)
                                .checkNow(),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                  ],

                  AppTextField(
                    label: 'Email',
                    controller: _emailCtrl,
                    hintText: 'nama@contoh.com',
                    keyboardType: TextInputType.emailAddress,
                    enabled: !auth.busy && !_registerBusy,
                    autofillHints: const [AutofillHints.email],
                  ),

                  if (!_registerMode) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Password',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      enabled: !auth.busy,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submitLogin(),
                      decoration: InputDecoration(
                        hintText: 'Masukkan password',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (displayError != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: c.dangerSoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: c.danger),
                      ),
                      child: Text(
                        displayError,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: c.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  if (_registerSuccess != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: c.successSoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: c.primary),
                      ),
                      child: Text(
                        _registerSuccess!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: _registerMode ? 'Kirim Email Verifikasi' : 'Masuk',
                    expand: true,
                    isLoading: auth.busy || _registerBusy,
                    onPressed: isOffline
                        ? null
                        : (_registerMode ? _submitRegisterEmail : _submitLogin),
                  ),

                  if (auth.registrationOpen || _registerMode) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: () => setState(() {
                        _registerMode = !_registerMode;
                        _localError = null;
                        _registerSuccess = null;
                      }),
                      child: Text(
                        _registerMode
                            ? 'Sudah punya akun? Masuk'
                            : 'Pemilik baru? Daftar toko',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
