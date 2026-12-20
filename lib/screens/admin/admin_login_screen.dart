import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/repository/admin_draw_repo.dart';
import 'package:tapni_app/screens/admin/admin_reported_draws_screen.dart';
import 'package:tapni_app/screens/help/help_ui.dart';
import 'package:tapni_app/utils/admin_session.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/auth_ui.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repo = AdminDrawRepo();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final res = await _repo.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    final token = res.data is Map ? res.data['token']?.toString() : null;
    if (!res.success || token == null || token.isEmpty) {
      showAppToast(
        context,
        res.message ?? context.l10n.adminLoginFailed,
        kind: AppToastKind.error,
      );
      return;
    }
    await AdminSession.saveToken(token);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      AppPageRoute(builder: (_) => const AdminReportedDrawsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
  final m = AuthScale.of(context);
    return Scaffold(
      backgroundColor: HelpUi.scaffold,
      body: SafeArea(
        child: Padding(
          padding: HelpUi.pagePad(m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  HelpCircleBackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.adminLoginTitle,
                      style: TextStyle(
                        fontSize: HelpUi.font(m, HelpUi.titleSize),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l10n.adminEmail),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.adminPassword),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.adminSignIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}