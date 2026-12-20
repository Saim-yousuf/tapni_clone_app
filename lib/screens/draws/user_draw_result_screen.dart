import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/my_draws_screen.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class UserDrawResultScreen extends StatefulWidget {
  const UserDrawResultScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<UserDrawResultScreen> createState() => _UserDrawResultScreenState();
}

class _UserDrawResultScreenState extends State<UserDrawResultScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  String? _error;
  BusinessDraw? _draw;
  bool _redirected = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.fetchPublicDraw(widget.drawId);
      if (!mounted) return;
      final draw = res.draw;
      if (draw == null) {
        setState(() {
          _loading = false;
          _error = context.l10n.drawsNotFound;
        });
        return;
      }
      if (draw.isActive && !draw.isEnded) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            AppPageRoute(
              builder: (_) => UserDrawDetailScreen(drawId: widget.drawId),
            ),
          );
        });
        return;
      }
      if (res.myWin != null) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pop();
        });
        return;
      }
      setState(() {
        _loading = false;
        _draw = draw;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draw = _draw;

    if (_redirected && _loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsResultScreenTitle,
        onBack: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!, textAlign: TextAlign.center))
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(draw!.title, style: DrawRef.h1),
                        const SizedBox(height: 8),
                        Text(
                          l10n.drawsWinners,
                          style: DrawRef.caption,
                        ),
                        Text(
                          '${draw.winnerCount}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.drawsWinnersPickedRandom,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: DrawRef.muted,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        const Spacer(),
                        DrawRefPrimaryButton(
                          label: l10n.drawsGoToMyDraws,
                          onPressed: () {
                            Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) => const MyDrawsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}