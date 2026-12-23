import 'package:flutter/material.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/business_draw_create_screen.dart';
import 'package:tapni_app/screens/draws/business_draw_detail_screen.dart';
import 'package:tapni_app/screens/draws/business_draw_share_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_catalog.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class BusinessDrawsHubScreen extends StatefulWidget {
  const BusinessDrawsHubScreen({super.key});

  @override
  State<BusinessDrawsHubScreen> createState() => _BusinessDrawsHubScreenState();
}

class _BusinessDrawsHubScreenState extends State<BusinessDrawsHubScreen> {
  final _repo = DrawRepo();
  int _tab = 0;
  bool _loading = true;
  String? _error;
  List<BusinessDraw> _draws = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  String? _statusFilter() {
    switch (_tab) {
      case 0:
        return 'active';
      case 1:
        return 'ended';
      case 2:
        return 'draft';
      default:
        return null;
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _repo.fetchBusinessDraws(status: _statusFilter());
      if (!mounted) return;
      setState(() {
        _loading = false;
        _draws = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _create() async {
    final created = await Navigator.of(context).push<Object?>(
      AppPageRoute(builder: (_) => const BusinessDrawCreateScreen()),
    );
    if (!mounted) return;
    if (created is Map && created['published'] == true) {
      final id = created['id']?.toString();
      if (id != null && id.isNotEmpty) {
        final draw = await _repo.fetchBusinessDraw(id);
        if (draw != null && mounted) {
          await Navigator.of(context).push(
            AppPageRoute(
              builder: (_) => BusinessDrawShareScreen(draw: draw),
            ),
          );
        }
      }
    }
    if (created != null) _load();
  }

  String _subtitle(BusinessDraw d, AppLocalizations l10n) {
    if (d.status == 'ended' || d.isEnded) {
      return l10n.drawsHubEnded;
    }
    if (d.endsAt == null) {
      return l10n.drawsHubNoEndDate;
    }
    final left = d.endsAt!.difference(DateTime.now()).inDays;
    final time = left >= 0 ? l10n.drawsHubDaysLeft(left) : l10n.drawsHubEnded;
    if (d.type == 'vote_poll') {
      final votes = d.voteOptions.fold<int>(
        0,
        (sum, o) => sum + ((o['votes'] as num?)?.toInt() ?? 0),
      );
      return l10n.drawsHubVotesDays(votes, time);
    }
    return l10n.drawsHubEntriesLine(d.joinedCount, time);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsHubTitle,
        onBack: () => Navigator.pop(context),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          DrawHubSegmentTabs(
            index: _tab,
            labels: [
              l10n.drawsTabActive,
              l10n.drawsTabEnded,
              l10n.drawsTabDraft,
            ],
            onChanged: (i) {
              setState(() => _tab = i);
              _load();
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : _draws.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.emoji_events_outlined,
                                    size: 48,
                                    color: DrawRef.muted,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n.drawsNoDrawsYet,
                                    textAlign: TextAlign.center,
                                    style: DrawRef.h2,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Create a giveaway, share the link, and grow your audience.',
                                    textAlign: TextAlign.center,
                                    style: DrawRef.caption,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: _draws.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final d = _draws[i];
                                return DrawHubListTile(
                                  title: d.title,
                                  subtitle: _subtitle(d, l10n),
                                  coverImage: d.coverImage,
                                  icon: drawTypeInfo(d.type)?.icon ??
                                      Icons.celebration_outlined,
                                  onTap: () async {
                                    if (d.status == 'draft') {
                                      await Navigator.of(context).push(
                                        AppPageRoute(
                                          builder: (_) => BusinessDrawCreateScreen(
                                            existingDrawId: d.id,
                                          ),
                                        ),
                                      );
                                    } else {
                                      await Navigator.of(context).push(
                                        AppPageRoute(
                                          builder: (_) =>
                                              BusinessDrawDetailScreen(
                                            drawId: d.id,
                                          ),
                                        ),
                                      );
                                    }
                                    if (mounted) _load();
                                  },
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: DrawRefPrimaryButton(
            label: l10n.drawsNewDraw,
            onPressed: _create,
          ),
        ),
      ),
    );
  }
}