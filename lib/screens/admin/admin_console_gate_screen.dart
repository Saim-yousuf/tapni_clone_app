import 'package:flutter/material.dart';
import 'package:tapni_app/screens/admin/admin_login_screen.dart';
import 'package:tapni_app/screens/admin/admin_reported_draws_screen.dart';
import 'package:tapni_app/utils/admin_session.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';

/// Routes to login or reported-draws list depending on admin JWT.
class AdminConsoleGateScreen extends StatefulWidget {
  const AdminConsoleGateScreen({super.key});

  @override
  State<AdminConsoleGateScreen> createState() => _AdminConsoleGateScreenState();
}

class _AdminConsoleGateScreenState extends State<AdminConsoleGateScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    final signedIn = await AdminSession.isSignedIn;
    if (!mounted) return;
    final next = signedIn
        ? const AdminReportedDrawsScreen()
        : const AdminLoginScreen();
    Navigator.of(context).pushReplacement(AppPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}