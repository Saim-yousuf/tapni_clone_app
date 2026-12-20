import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class BusinessPublicDrawsScreen extends StatefulWidget {
  const BusinessPublicDrawsScreen({
    super.key,
    required this.businessId,
    this.businessName,
  });

  final String businessId;
  final String? businessName;

  @override
  State<BusinessPublicDrawsScreen> createState() =>
      _BusinessPublicDrawsScreenState();
}

class _BusinessPublicDrawsScreenState extends State<BusinessPublicDrawsScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  String? _error;
  List<BusinessDraw> _draws = const [];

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
      final list = await _repo.fetchBusinessPublicDraws(widget.businessId);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _draws = list.where((d) => d.isActive).toList();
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
    final title =
        widget.businessName?.trim().isNotEmpty == true
            ? widget.businessName!
            : l10n.drawsProfileChip;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: title,
        onBack: () => Navigator.pop(context),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      TextButton(
                        onPressed: _load,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                )
              : _draws.isEmpty
                  ? Center(
                      child: Text(
                        l10n.drawsNoActiveDraws,
                        style: DrawRef.caption,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _draws.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final d = _draws[i];
                          return DrawHubListTile(
                            title: d.title,
                            subtitle: l10n.drawsJoinedCount(d.joinedCount),
                            coverImage: d.coverImage,
                            icon: Icons.emoji_events_outlined,
                            onTap: () {
                              Navigator.of(context).push(
                                AppPageRoute(
                                  builder: (_) =>
                                      UserDrawDetailScreen(drawId: d.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
    );
  }
}