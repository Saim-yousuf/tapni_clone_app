import 'package:flutter/material.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/user_draw_detail_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class MyDrawsScreen extends StatefulWidget {
  const MyDrawsScreen({super.key});

  @override
  State<MyDrawsScreen> createState() => _MyDrawsScreenState();
}

class _MyDrawsScreenState extends State<MyDrawsScreen>
    with SingleTickerProviderStateMixin {
  final _repo = DrawRepo();
  late final TabController _tabs;
  bool _loading = true;
  List<MyDrawRow> _rows = const [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await _repo.fetchMyDraws();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _rows = rows;
    });
  }

  List<MyDrawRow> get _joined => _rows.where((r) => !r.won).toList();
  List<MyDrawRow> get _won => _rows.where((r) => r.won).toList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = _tabs.index == 0 ? _joined : _won;
    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsMyDrawsTitle,
        onBack: () => Navigator.pop(context),
      ),
      body: Column(
          children: [
            const SizedBox(height: 8),
            DrawHubSegmentTabs(
              index: _tabs.index,
              labels: [l10n.drawsTabJoined, l10n.drawsTabWon],
              onChanged: (i) {
                _tabs.animateTo(i);
                setState(() {});
              },
            ),
            const SizedBox(height: 4),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : list.isEmpty
                      ? DrawEmptyState(title: l10n.drawsNoDrawsYet)
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: DrawRef.listPadding,
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final row = list[i];
                              return DrawHubListTile(
                                title: row.title,
                                subtitle: row.listSubtitle(l10n),
                                coverImage: row.coverImage,
                                onTap: () {
                                  Navigator.of(context).push(
                                    AppPageRoute(
                                      builder: (_) => UserDrawDetailScreen(
                                        drawId: row.drawId,
                                      ),
                                    ),
                                  );
                                },
                                icon: row.won
                                    ? Icons.emoji_events_outlined
                                    : Icons.confirmation_number_outlined,
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
    );
  }
}