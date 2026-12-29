import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/draw_condition_editor_sheet.dart';
import 'package:tapni_app/screens/draws/draw_create_type_fields.dart';
import 'package:tapni_app/utils/draw_defaults.dart';
import 'package:tapni_app/utils/photos_helper.dart';
import 'package:tapni_app/screens/social_links_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_social_links.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/widgets/draw_preview_card.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

class BusinessDrawCreateScreen extends StatefulWidget {
  const BusinessDrawCreateScreen({super.key, this.existingDrawId});

  final String? existingDrawId;

  @override
  State<BusinessDrawCreateScreen> createState() =>
      _BusinessDrawCreateScreenState();
}

class _BusinessDrawCreateScreenState extends State<BusinessDrawCreateScreen> {
  final _repo = DrawRepo();
  final _page = PageController();
  int _step = 0;
  bool _busy = false;
  bool _loadingDraft = false;
  String? _editDrawId;
  bool _rulesLocked = false;
  bool _purchaseAllowed = true;

  String _type = 'social_giveaway';
  final _title = TextEditingController();
  final _prize1 = TextEditingController();
  final _prize2 = TextEditingController();
  final _prize3 = TextEditingController();
  DateTime _starts = DateTime.now();
  DateTime _ends = DateTime.now().add(const Duration(days: 15));
  final _winners = TextEditingController(text: '1');
  final _maxEntries = TextEditingController(text: '0');
  final _audienceCity = TextEditingController();
  final _quizQuestion = TextEditingController();
  final _quizAnswer = TextEditingController();
  final _matchTitle = TextEditingController();
  final _matchTeam1 = TextEditingController();
  final _matchTeam2 = TextEditingController();
  final _voteQuestion = TextEditingController();
  final _voteOpt1 = TextEditingController();
  final _voteOpt2 = TextEditingController();
  final _voteOpt3 = TextEditingController();
  final _namePickerWinners = TextEditingController(text: '1');
  final _purchaseMin = TextEditingController(text: '0');
  bool _allowPurchase = true;
  bool _matchCollectScore = false;
  DateTime? _matchStartsAt;
  String? _coverBase64;

  List<DrawCondition> _conditions =
      List<DrawCondition>.from(
        DrawCreateDefaults.defaultConditions('social_giveaway'),
      );
  final Map<String, bool> _conditionOn = {};
  String _audience = 'everyone';
  final Set<String> _anyOneKinds = {};

  @override
  void initState() {
    super.initState();
    for (final c in _conditions) {
      _conditionOn[c.id] = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_loadCountryPurchaseFlag());
      unawaited(_loadProfileSocialLinks());
      final id = widget.existingDrawId;
      if (id != null && id.isNotEmpty) {
        unawaited(_loadExistingDraw(id));
      }
    });
  }

  Future<void> _loadCountryPurchaseFlag() async {
    if (!mounted) return;
    final country =
        context.read<ProfileProvider>().profile.country?.trim() ?? '';
    if (country.isEmpty) return;
    final allowed = await _repo.fetchPurchaseAllowedForCountry(country);
    if (!mounted) return;
    setState(() {
      _purchaseAllowed = allowed;
      if (!allowed) {
        for (final c in _conditions) {
          if (c.kind == 'order_booking' || c.kind == 'minimum_bill') {
            _conditionOn[c.id] = false;
          }
        }
        _allowPurchase = false;
      }
    });
  }

  Future<void> _loadExistingDraw(String id) async {
    setState(() => _loadingDraft = true);
    final draw = await _repo.fetchBusinessDraw(id);
    if (!mounted) return;
    if (draw == null || draw.status != 'draft') {
      setState(() => _loadingDraft = false);
      showAppToast(
        context,
        context.l10n.drawsNotFound,
        kind: AppToastKind.warning,
      );
      Navigator.pop(context);
      return;
    }
    setState(() {
      _loadingDraft = false;
      _editDrawId = draw.id;
      _rulesLocked = draw.rulesLocked;
      _type = draw.type;
      _title.text = draw.title;
      final prizes = draw.prizes;
      if (prizes.isNotEmpty) _prize1.text = prizes.first.label;
      if (prizes.length > 1) _prize2.text = prizes[1].label;
      if (prizes.length > 2) _prize3.text = prizes[2].label;
      if (draw.startsAt != null) _starts = draw.startsAt!.toLocal();
      if (draw.endsAt != null) _ends = draw.endsAt!.toLocal();
      _winners.text = '${draw.winnerCount}';
      _maxEntries.text = draw.maxEntries > 0 ? '${draw.maxEntries}' : '0';
      _audience = draw.audience;
      _audienceCity.text = draw.audienceCity;
      _conditions = List<DrawCondition>.from(draw.conditions);
      _conditionOn.clear();
      for (final c in _conditions) {
        _conditionOn[c.id] = true;
      }
      if (draw.coverImage != null && draw.coverImage!.isNotEmpty) {
        _coverBase64 = draw.coverImage;
      }
      if (draw.quizQuestion != null && draw.quizQuestion!.isNotEmpty) {
        _quizQuestion.text = draw.quizQuestion!;
      }
      if (draw.quizAnswer != null && draw.quizAnswer!.isNotEmpty) {
        _quizAnswer.text = draw.quizAnswer!;
      }
      if (draw.voteQuestion != null && draw.voteQuestion!.isNotEmpty) {
        _voteQuestion.text = draw.voteQuestion!;
      }
      final voteOpts = draw.voteOptions;
      if (voteOpts.isNotEmpty) {
        _voteOpt1.text = voteOpts[0]['label']?.toString() ?? '';
      }
      if (voteOpts.length > 1) {
        _voteOpt2.text = voteOpts[1]['label']?.toString() ?? '';
      }
      if (voteOpts.length > 2) {
        _voteOpt3.text = voteOpts[2]['label']?.toString() ?? '';
      }
      if (draw.matchTitle != null && draw.matchTitle!.isNotEmpty) {
        _matchTitle.text = draw.matchTitle!;
      }
      if (draw.matchTeams.length >= 2) {
        _matchTeam1.text = draw.matchTeams[0];
        _matchTeam2.text = draw.matchTeams[1];
      }
      if (draw.matchStartsAt != null) {
        _matchStartsAt = draw.matchStartsAt!.toLocal();
      }
      _matchCollectScore = draw.matchCollectScore;
    });
  }

  bool _showCondition(DrawCondition c) {
    if (!_purchaseAllowed &&
        (c.kind == 'order_booking' || c.kind == 'minimum_bill')) {
      return false;
    }
    return true;
  }

  String? _apiErrorCode(ApiResponse res) {
    if (res.data is! Map) return null;
    return (res.data as Map)['code']?.toString();
  }

  List<DrawCondition> get _enabledConditions =>
      _conditions.where((c) => _conditionOn[c.id] != false).toList();

  List<DrawCondition> get _activeConditions =>
      mergeAnyOneLinks(_enabledConditions, _anyOneKinds);

  Future<void> _openProfileLinks() async {
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => const SocialLinksScreen()),
    );
    if (!mounted) return;
    setState(() => _mergeProfileSocialIntoConditions());
  }

  void _replaceCondition(DrawCondition edited) {
    final i = _conditions.indexWhere((x) => x.id == edited.id);
    if (i < 0) return;
    final next = List<DrawCondition>.from(_conditions);
    next[i] = edited;
    _conditions = next;
  }

  void _setType(String id) {
    setState(() {
      _type = id;
      _conditions = List<DrawCondition>.from(
        DrawCreateDefaults.defaultConditions(id),
      );
      _conditionOn.clear();
      _anyOneKinds.clear();
      for (final c in _conditions) {
        _conditionOn[c.id] = c.required || c.kind != 'order_booking';
      }
      if (id == 'social_giveaway') {
        _mergeProfileSocialIntoConditions();
      }
    });
  }

  Future<void> _loadProfileSocialLinks() async {
    final profile = context.read<ProfileProvider>();
    if (!profile.hasLoadedProfile) {
      await profile.fetchProfile();
    }
    if (!mounted || _type != 'social_giveaway' || _editDrawId != null) return;
    setState(() => _mergeProfileSocialIntoConditions());
  }

  void _mergeProfileSocialIntoConditions() {
    final profile = context.read<ProfileProvider>();
    final opts = drawSocialOptionsFromLinks(profile.profile.socialLinks);
    if (opts.isEmpty) return;
    final bonuses = _conditions.where((c) => !c.required).toList();
    final social = buildSocialGiveawayConditions(
      followBarqody: false,
      selectedLinks: opts,
      inviteBonus: bonuses.any((c) => c.kind == 'invite_friend'),
    );
    final merged = <DrawCondition>[
      ...social.where((c) => c.kind.startsWith('open_')),
      ...bonuses,
    ];
  if (!merged.any((c) => c.kind == 'invite_friend')) {
      final invite = social.where((c) => c.kind == 'invite_friend');
      merged.addAll(invite);
    }
    _conditions = merged;
    for (final c in _conditions) {
      _conditionOn.putIfAbsent(c.id, () => true);
    }
  }

  @override
  void dispose() {
    _page.dispose();
    _title.dispose();
    _prize1.dispose();
    _prize2.dispose();
    _prize3.dispose();
    _winners.dispose();
    _maxEntries.dispose();
    _audienceCity.dispose();
    _quizQuestion.dispose();
    _quizAnswer.dispose();
    _matchTitle.dispose();
    _matchTeam1.dispose();
    _matchTeam2.dispose();
    _voteQuestion.dispose();
    _voteOpt1.dispose();
    _voteOpt2.dispose();
    _voteOpt3.dispose();
    _namePickerWinners.dispose();
    _purchaseMin.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    if (!await PhotosHelper.ensurePickFromGallery()) return;
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _coverBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    });
  }

  String? _typeConfigError() {
    switch (_type) {
      case 'quiz':
        if (_quizQuestion.text.trim().isEmpty || _quizAnswer.text.trim().isEmpty) {
          return 'Add quiz question and correct answer.';
        }
      case 'vote_poll':
        if (_voteQuestion.text.trim().isEmpty) {
          return 'Add poll question and at least two options.';
        }
        final labels = [
          _voteOpt1.text.trim(),
          _voteOpt2.text.trim(),
          _voteOpt3.text.trim(),
        ].where((s) => s.isNotEmpty).length;
        if (labels < 2) return 'Add poll question and at least two options.';
      case 'match_predict':
        if (_matchTitle.text.trim().isEmpty ||
            _matchTeam1.text.trim().isEmpty ||
            _matchTeam2.text.trim().isEmpty) {
          return 'Add match title and both teams.';
        }
    }
    return null;
  }

  void _next() {
    // Step 0 = choose type only; title is entered on step 1 (Prize & dates).
    if (_step == 1 && _title.text.trim().isEmpty) {
      showAppToast(
        context,
        context.l10n.drawsCreateAddTitleToast,
        kind: AppToastKind.warning,
      );
      return;
    }
    if (_step == 1) {
      final typeErr = _typeConfigError();
      if (typeErr != null) {
        showAppToast(context, typeErr, kind: AppToastKind.warning);
        return;
      }
      if (!_ends.isAfter(_starts)) {
        showAppToast(
          context,
          'End time must be after start time.',
          kind: AppToastKind.warning,
        );
        return;
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (_step < 3) {
      setState(() => _step += 1);
      _page.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _submit(publish: true);
    }
  }

  Future<void> _submit({required bool publish}) async {
    if (_busy) return;
    if (_title.text.trim().isEmpty) {
      showAppToast(
        context,
        context.l10n.drawsCreateAddTitleToast,
        kind: AppToastKind.warning,
      );
      return;
    }
    final typeErr = _typeConfigError();
    if (typeErr != null) {
      showAppToast(context, typeErr, kind: AppToastKind.warning);
      return;
    }
    if (!_ends.isAfter(_starts)) {
      showAppToast(
        context,
        'End time must be after start time.',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (publish && !_ends.isAfter(DateTime.now())) {
      showAppToast(
        context,
        'Set an end date and time in the future before publishing.',
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _busy = true);
    final prizes = <DrawPrize>[];
    if (_prize1.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 1, label: _prize1.text.trim()));
    }
    if (_prize2.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 2, label: _prize2.text.trim()));
    }
    if (_prize3.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 3, label: _prize3.text.trim()));
    }

    final voteOptions = [
      {'id': 'opt_1', 'label': _voteOpt1.text.trim(), 'votes': 0},
      {'id': 'opt_2', 'label': _voteOpt2.text.trim(), 'votes': 0},
      {'id': 'opt_3', 'label': _voteOpt3.text.trim(), 'votes': 0},
    ].where((o) => (o['label'] as String).isNotEmpty).toList();
    final body = DrawCreateDefaults.bodyForType(
      type: _type,
      title: _title.text.trim(),
      prizes: prizes,
      startsAt: _starts,
      endsAt: _ends,
      winnerCount: int.tryParse(_winners.text) ?? 1,
      maxEntries: int.tryParse(_maxEntries.text) ?? 0,
      audience: _audience,
      audienceCity: _audienceCity.text.trim(),
      conditions: _activeConditions,
      coverImage: _coverBase64,
      quizQuestion: _quizQuestion.text,
      quizAnswer: _quizAnswer.text,
      matchTitle: _matchTitle.text,
      matchStartsAt: _matchStartsAt,
      matchTeams: [_matchTeam1.text.trim(), _matchTeam2.text.trim()],
      matchCollectScore: _matchCollectScore,
      voteQuestion: _voteQuestion.text,
      voteOptions: voteOptions,
      namePickerWinnerCount: int.tryParse(_namePickerWinners.text) ?? 1,
      purchaseMinAmount: double.tryParse(_purchaseMin.text) ?? 0,
      allowPurchaseCondition: _allowPurchase,
      publish: publish,
    );

    ApiResponse res;
    if (_editDrawId != null) {
      res = await _repo.updateDraw(_editDrawId!, body);
      if (res.success && publish) {
        res = await _repo.publishDraw(_editDrawId!);
      }
    } else {
      res = await _repo.createDraw(body);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.success) {
      String? newId = _editDrawId;
      final raw = res.data;
      if (raw is Map) {
        final data = raw['data'] is Map ? raw['data'] as Map : raw;
        newId = data['id']?.toString() ?? data['_id']?.toString() ?? newId;
      }
      if (publish && mounted) {
        showAppToast(
          context,
          'Draw published. Share it to get entries.',
          kind: AppToastKind.success,
        );
      }
      Navigator.pop(context, {
        'published': publish,
        'id': newId,
      });
    } else {
      final code = _apiErrorCode(res);
      showAppToast(
        context,
        code == 'DRAW_RULES_LOCKED'
            ? context.l10n.drawsRulesLockedNotice
            : (res.message ?? context.l10n.drawsCreateCouldNotSave),
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _starts : _ends;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final dt = DateTime(
      picked.year,
      picked.month,
      picked.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (start) {
        _starts = dt;
      } else {
        _ends = dt;
      }
    });
  }

  Future<void> _pickMatchKickoff() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _matchStartsAt ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_matchStartsAt ?? DateTime.now()),
    );
    if (time == null) return;
    setState(() {
      _matchStartsAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time.hour,
        time.minute,
      );
    });
  }

  /// Same [TextField] + [InputDecoration] pattern as rest of the app (theme / WaUi).
  Widget _drawField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DrawKeepVisible(child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: drawWizardInputDecoration(label, hint: hint),
      )),
    );
  }

  List<String> _previewTypeLines() {
    switch (_type) {
      case 'quiz':
        if (_quizQuestion.text.trim().isEmpty) return const [];
        return [
          'Q: ${_quizQuestion.text.trim()}',
          if (_quizAnswer.text.trim().isNotEmpty) 'Answer hidden until join',
        ];
      case 'vote_poll':
        final opts = [
          _voteOpt1.text.trim(),
          _voteOpt2.text.trim(),
          _voteOpt3.text.trim(),
        ].where((s) => s.isNotEmpty).toList();
        if (_voteQuestion.text.trim().isEmpty && opts.isEmpty) return const [];
        return [
          if (_voteQuestion.text.trim().isNotEmpty) _voteQuestion.text.trim(),
          ...opts.map((o) => '· $o'),
        ];
      case 'match_predict':
        return [
          if (_matchTitle.text.trim().isNotEmpty) _matchTitle.text.trim(),
          '${_matchTeam1.text.trim()} vs ${_matchTeam2.text.trim()}',
        ];
      default:
        return const [];
    }
  }

  List<DrawPrize> _previewPrizes() {
    final prizes = <DrawPrize>[];
    if (_prize1.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 1, label: _prize1.text.trim()));
    }
    if (_prize2.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 2, label: _prize2.text.trim()));
    }
    if (_prize3.text.trim().isNotEmpty) {
      prizes.add(DrawPrize(rank: 3, label: _prize3.text.trim()));
    }
    return prizes;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stepLabels = [
      l10n.drawsCreateStepChooseType,
      l10n.drawsCreateStepPrizeDates,
      l10n.drawsCreateStepConditions,
      l10n.drawsCreateStepPreview,
    ];
    final businessName = (context.watch<ProfileProvider>().profile.businessName ?? '')
            .trim()
            .isNotEmpty
        ? context.watch<ProfileProvider>().profile.businessName!.trim()
        : l10n.drawsBusinessFallback;
    final maxLabel = (int.tryParse(_maxEntries.text) ?? 0) <= 0
        ? l10n.drawsMaxEntriesNoLimit
        : _maxEntries.text;

    Future<void> back() async {
      if (_step == 0) {
        final dirty = _title.text.trim().isNotEmpty ||
            _prize1.text.trim().isNotEmpty ||
            _coverBase64 != null;
        if (dirty) {
          final leave = await showDialog<bool>(
            context: context,
            builder: (ctx) => DrawAlertDialog(
              title: const Text('Discard draw?'),
              content: const Text('Your changes will be lost.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Discard'),
                ),
              ],
            ),
          );
          if (leave != true) return;
        }
        if (mounted) Navigator.pop(context);
      } else {
        setState(() => _step -= 1);
        _page.previousPage(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    }

    if (_loadingDraft) {
      return Scaffold(
        backgroundColor: DrawRef.page,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        back();
      },
      child: Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: _step == 0 ? l10n.drawsNewDraw : stepLabels[_step],
        onBack: back,
        stepText: _step == 0 ? null : '$_step/3',
      ),
      body: Column(
        children: [
          DrawWizardStepDots(step: _step),
          if (_step == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(DrawRef.padH, 0, DrawRef.padH, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.drawsCreateStepChooseType,
                  style: DrawRef.h2,
                ),
              ),
            ),
          Expanded(
            child: PageView(
              controller: _page,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DrawTypeSelectGrid(
                      selectedId: _type,
                      onSelect: _setType,
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    DrawCoverHeader(
                      coverBase64: _coverBase64,
                      onChangePhoto: _pickCover,
                      changeLabel: _coverBase64 != null
                          ? l10n.drawsCreateChangePhoto
                          : 'Add cover photo',
                    ),
                    const SizedBox(height: 20),
                    DrawFormSection(
                      title: l10n.drawsCreateBasicsSection,
                      subtitle: l10n.drawsCreateBasicsSubtitle,
                      child: Column(
                        children: [
                          _drawField(l10n.drawsCreateDrawTitleLabel, _title),
                          _drawField(l10n.drawsPrizeFirst, _prize1),
                          _drawField(
                            l10n.drawsCreatePrizeSecondOptional,
                            _prize2,
                          ),
                          _drawField(
                            l10n.drawsCreatePrizeThirdOptional,
                            _prize3,
                          ),
                          DrawDateFieldRow(
                            startLabel: l10n.drawsCreateStarts,
                            endLabel: l10n.drawsCreateEnds,
                            startsAt: _starts,
                            endsAt: _ends,
                            onPickStart: () => _pickDate(start: true),
                            onPickEnd: () => _pickDate(start: false),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _drawField(
                                  l10n.drawsCreateWinnersCount,
                                  _winners,
                                  keyboard: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _drawField(
                                  l10n.drawsCreateMaxEntries,
                                  _maxEntries,
                                  keyboard: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          ListenableBuilder(
                            listenable: Listenable.merge(
                              [_prize1, _prize2, _prize3, _winners],
                            ),
                            builder: (context, _) {
                              final filled = [_prize1, _prize2, _prize3]
                                  .where((p) => p.text.trim().isNotEmpty)
                                  .length;
                              final winners = int.tryParse(_winners.text) ?? 1;
                              if (filled == 0 || winners <= filled) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF6E5),
                                  borderRadius:
                                      BorderRadius.circular(DrawRef.radius),
                                ),
                                child: Text(
                                  'You have fewer prizes than winners. Add more prize labels or lower winner count.',
                                style: DrawRef.caption.copyWith(
                                  color: Colors.orange.shade900,
                                  height: 1.4,
                                ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    if (const {
                      'quiz',
                      'match_predict',
                      'vote_poll',
                      'name_picker',
                      'buyer_draw',
                    }.contains(_type))
                    DrawFormSection(
                      title: l10n.drawTypeTitle(_type),
                      subtitle: 'Details for this draw type.',
                      child: DrawCreateTypeFields(
                      type: _type,
                      quizQuestion: _quizQuestion,
                      quizAnswer: _quizAnswer,
                      matchTitle: _matchTitle,
                      matchTeam1: _matchTeam1,
                      matchTeam2: _matchTeam2,
                      voteQuestion: _voteQuestion,
                      voteOpt1: _voteOpt1,
                      voteOpt2: _voteOpt2,
                      voteOpt3: _voteOpt3,
                      namePickerWinners: _namePickerWinners,
                      purchaseMin: _purchaseMin,
                      allowPurchase: _allowPurchase,
                      onPurchaseMin: (_) => setState(() {}),
                      onAllowPurchase: (v) => setState(() => _allowPurchase = v),
                      matchCollectScore: _matchCollectScore,
                      onMatchCollectScore: (v) =>
                          setState(() => _matchCollectScore = v),
                      matchStartsAt: _matchStartsAt,
                      onPickMatchKickoff: _pickMatchKickoff,
                      ),
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(l10n.drawsCreateToEnterRequired, style: DrawRef.h2),
                    const SizedBox(height: 8),
                    if (_rulesLocked)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l10n.drawsRulesLockedNotice,
                          style: TextStyle(color: DrawRef.muted),
                        ),
                      ),
                    for (final c in _conditions
                        .where((c) => c.required && _showCondition(c)))
                      DrawConditionToggleTile(
                        icon: DrawConditionToggleTile.iconForKind(c.kind),
                        title: c.label,
                        subtitle: c.detail,
                        enabled: _conditionOn[c.id] ?? true,
                        onChanged: (v) =>
                            setState(() => _conditionOn[c.id] = v),
                        onEdit: () async {
                          final edited = await showDrawConditionEditorSheet(
                            context,
                            existing: c,
                          );
                          if (edited != null) {
                            setState(() => _replaceCondition(edited));
                          }
                        },
                      ),
                    for (final repeated
                        in repeatedSocialKinds(_enabledConditions).entries) ...[
                      const SizedBox(height: 8),
                      Text(
                        'You have ${repeated.value} ${drawPlatformName(repeated.key)} links',
                        style: DrawRef.caption,
                      ),
                      const SizedBox(height: 8),
                      DrawAudienceSegment(
                        value: _anyOneKinds.contains(repeated.key)
                            ? 'any'
                            : 'all',
                        onChanged: (v) => setState(() {
                          if (v == 'any') {
                            _anyOneKinds.add(repeated.key);
                          } else {
                            _anyOneKinds.remove(repeated.key);
                          }
                        }),
                        labels: const [
                          ('all', 'All required'),
                          ('any', 'Any one'),
                        ],
                      ),
                    ],
                    if (_type == 'social_giveaway' &&
                        _editDrawId == null &&
                        !_conditions.any((c) => c.kind.startsWith('open_'))) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Add Instagram, Facebook or TikTok links to your profile and they will appear here.',
                        style: DrawRef.caption,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: _openProfileLinks,
                          child: const Text('Add profile links'),
                        ),
                      ),
                    ],
                    if (_conditions
                        .any((c) => !c.required && _showCondition(c))) ...[
                    const SizedBox(height: 12),
                    Text(l10n.drawsBonusChances, style: DrawRef.h2),
                    const SizedBox(height: 8),
                    for (final c in _conditions
                        .where((c) => !c.required && _showCondition(c)))
                      DrawConditionToggleTile(
                        icon: DrawConditionToggleTile.iconForKind(c.kind),
                        title: c.label,
                        subtitle: c.detail.isNotEmpty
                            ? c.detail
                            : l10n.drawsCreateBonusSubtitle(
                                c.bonusEntries,
                                c.maxBonus,
                              ),
                        enabled: _conditionOn[c.id] ?? true,
                        onChanged: (v) =>
                            setState(() => _conditionOn[c.id] = v),
                        onEdit: () async {
                          final edited = await showDrawConditionEditorSheet(
                            context,
                            existing: c,
                          );
                          if (edited != null) {
                            setState(() => _replaceCondition(edited));
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(l10n.drawsCreateWhoCanJoin, style: DrawRef.h2),
                    const SizedBox(height: 10),
                    DrawAudienceSegment(
                      value: _audience,
                      onChanged: (v) => setState(() => _audience = v),
                      labels: [
                        ('everyone', l10n.drawsCreateAudienceEveryone),
                        ('followers', l10n.drawsCreateAudienceFollowers),
                        ('new_customers', l10n.drawsCreateAudienceNewCustomers),
                      ],
                    ),
                    if (_audience == 'city') ...[
                      const SizedBox(height: 10),
                      _drawField(l10n.drawsCreateCityName, _audienceCity),
                    ],
                    const SizedBox(height: 12),
                    DrawRefOutlineButton(
                      icon: Icons.add_rounded,
                      label: l10n.drawsCreateAddEntryStep,
                      onPressed: () async {
                        final added = await showDrawConditionEditorSheet(
                          context,
                        );
                        if (added != null) {
                          final dup = _conditions.any((c) => c.kind == added.kind);
                          if (dup) {
                            showAppToast(
                              context,
                              'That step type is already on the list.',
                              kind: AppToastKind.warning,
                            );
                            return;
                          }
                          setState(() {
                            _conditions = [..._conditions, added];
                            _conditionOn[added.id] = true;
                          });
                        }
                      },
                    ),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    Text(l10n.drawsCreatePreviewIntro, style: DrawRef.caption),
                    const SizedBox(height: 14),
                    DrawPublishPreviewCard(
                      title: _title.text.trim().isEmpty
                          ? l10n.drawsCreateDrawTitleLabel
                          : _title.text.trim(),
                      businessName: businessName,
                      startsAt: _starts,
                      endsAt: _ends,
                      coverBase64: _coverBase64,
                      prizes: _previewPrizes(),
                      winnerCount: int.tryParse(_winners.text) ?? 1,
                      drawType: _type,
                      typePreviewLines: _previewTypeLines(),
                      requiredLabels: _activeConditions
                          .where((c) => c.required)
                          .map((c) => c.label)
                          .toList(),
                      bonusLabels: _activeConditions
                          .where((c) => !c.required)
                          .map((c) => c.label)
                          .toList(),
                      fairnessNote: l10n.drawsCreateFairnessAfterClose,
                      lockNote: l10n.drawsCreateLockAfterFirstEntry,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: _step == 3
                ? Column(
                    children: [
                      DrawRefPrimaryButton(
                        label: l10n.drawsCreatePublishDraw,
                        loading: _busy,
                        onPressed: _busy ? null : _next,
                      ),
                      const SizedBox(height: 10),
                      DrawRefOutlineButton(
                        label: l10n.drawsCreateSaveDraft,
                        onPressed: _busy ? null : () => _submit(publish: false),
                      ),
                    ],
                  )
                : DrawRefPrimaryButton(
                    label: l10n.continueLabel,
                    loading: _busy,
                    onPressed: _busy ? null : _next,
                  ),
          ),
        ],
      ),
    ),
    );
  }
}