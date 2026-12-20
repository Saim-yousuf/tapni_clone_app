import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/draw_winner_claim_body.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class UserDrawWinnerScreen extends StatefulWidget {
  const UserDrawWinnerScreen({super.key, required this.drawId});

  final String drawId;

  @override
  State<UserDrawWinnerScreen> createState() => _UserDrawWinnerScreenState();
}

class _UserDrawWinnerScreenState extends State<UserDrawWinnerScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  String? _error;
  BusinessDraw? _draw;
  DrawWinner? _win;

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
      if (res.draw == null) {
        setState(() {
          _loading = false;
          _error = context.l10n.drawsNotFound;
        });
        return;
      }
      if (res.myWin == null) {
        setState(() {
          _loading = false;
          _error = context.l10n.drawsNotFound;
        });
        return;
      }
      setState(() {
        _loading = false;
        _draw = res.draw;
        _win = res.myWin;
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
    final win = _win;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsCongratulations,
        onBack: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!, textAlign: TextAlign.center))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        DrawWinnerClaimBody(
                          win: win!,
                          drawTitle: draw!.title,
                          businessName:
                              draw.businessName ?? l10n.drawsBusinessFallback,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}