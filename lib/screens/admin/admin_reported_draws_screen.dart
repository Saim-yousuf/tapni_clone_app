import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/repository/admin_draw_repo.dart';
import 'package:tapni_app/screens/admin/admin_login_screen.dart';
import 'package:tapni_app/screens/help/help_ui.dart';
import 'package:tapni_app/utils/admin_session.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/auth_ui.dart';

class AdminReportedDrawsScreen extends StatefulWidget {
  const AdminReportedDrawsScreen({super.key});

  @override
  State<AdminReportedDrawsScreen> createState() =>
      _AdminReportedDrawsScreenState();
}

class _AdminReportedDrawsScreenState extends State<AdminReportedDrawsScreen> {
  final _repo = AdminDrawRepo();
  bool _loading = true;
  List<AdminReportedDraw> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final signedIn = await AdminSession.isSignedIn;
    if (!signedIn) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        AppPageRoute(builder: (_) => const AdminLoginScreen()),
      );
      return;
    }
    final rows = await _repo.fetchReported();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _rows = rows;
    });
  }

  Future<void> _signOut() async {
    await AdminSession.clear();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      AppPageRoute(builder: (_) => const AdminLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = AuthScale.of(context);
    return Scaffold(
      backgroundColor: HelpUi.scaffold,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: HelpUi.headerPad(m),
              child: Row(
                children: [
                  HelpCircleBackButton(onTap: () => Navigator.pop(context)),
                  Expanded(
                    child: Text(
                      l10n.adminReportedDrawsTitle,
                      style: TextStyle(
                        fontSize: HelpUi.font(m, HelpUi.titleSize),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _signOut,
                    child: Text(l10n.adminSignOut),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _rows.isEmpty
                      ? Center(child: Text(l10n.adminNoReportedDraws))
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: HelpUi.pagePad(m),
                            itemCount: _rows.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final d = _rows[i];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(d.title),
                                subtitle: Text(
                                  '${d.businessName} · ${l10n.adminReports(d.reportCount)}',
                                ),
                                trailing: d.adminStopped
                                    ? Chip(
                                        label: Text(l10n.adminStoppedBadge),
                                      )
                                    : null,
                                onTap: () => _showActions(d),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showActions(AdminReportedDraw d) async {
    final l10n = context.l10n;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(d.title),
              subtitle: Text(l10n.adminReports(d.reportCount)),
            ),
            ListTile(
              leading: const Icon(Icons.stop_circle_outlined),
              title: Text(l10n.adminStopDraw),
              onTap: () => Navigator.pop(ctx, 'stop'),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: Text(l10n.adminClearReports),
              onTap: () => Navigator.pop(ctx, 'clear'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final res = action == 'stop'
        ? await _repo.stopDraw(d.id)
        : await _repo.clearReports(d.id);
    if (!mounted) return;
    showAppToast(
      context,
      res.success
          ? (action == 'stop'
              ? l10n.adminDrawStopped
              : l10n.adminReportsCleared)
          : (res.message ?? l10n.adminLoginFailed),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
    if (res.success) await _load();
  }
}