import 'package:provider/provider.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tapni_app/helper/image_helper.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/invitation_design.dart';
import 'package:tapni_app/models/loyalty_card_design.dart';
import 'package:tapni_app/models/reward.dart';
import 'package:tapni_app/repository/reward_repo.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/utils/business_card_export_helper.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/invitation_design_renderer.dart';
import 'package:tapni_app/screens/loyalty_program/business/loyalty_program_success_screen.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/design_color_picker_sheet.dart';
import 'package:tapni_app/widgets/loyalty_card_design_renderer.dart';
import 'package:tapni_app/widgets/app_toast.dart';

/// Full Canva-style loyalty stamp-card editor (same tools as invitations).
class LoyaltyDesignEditorScreen extends StatefulWidget {
  final LoyaltyCardDesign design;
  final String? existingProgramId;
  final RewardProgram? existingProgram;

  const LoyaltyDesignEditorScreen({
    super.key,
    required this.design,
    this.existingProgramId,
    this.existingProgram,
  });

  @override
  State<LoyaltyDesignEditorScreen> createState() =>
      _LoyaltyDesignEditorScreenState();
}

enum _DockPanel { none, add, background, style, arrange, more }

String _defaultStyleKey(DesignLayer layer) {
  switch (layer.type) {
    case DesignLayerType.text:
    case DesignLayerType.iconField:
      return 'font';
    case DesignLayerType.stampGrid:
      return 'stamps';
    case DesignLayerType.qr:
      return 'qrColor';
    default:
      return 'opacity';
  }
}

const _styleDirectActionKeys = {'stampIcon', 'emptyIcon', 'lock'};

List<({String key, IconData icon, String label})> _styleTabsForLayer(
  DesignLayer layer,
  BuildContext context,
) {
  final tabs = <({String key, IconData icon, String label})>[];

  if (layer.type == DesignLayerType.text ||
      layer.type == DesignLayerType.iconField) {
    tabs.add((key: 'font', icon: Icons.font_download_outlined, label: 'Font'));
    tabs.add((key: 'size', icon: Icons.format_size_rounded, label: 'Size'));
    tabs.add((
      key: 'textStyle',
      icon: Icons.format_bold_rounded,
      label: 'Style',
    ));
    tabs.add((
      key: 'align',
      icon: Icons.format_align_center_rounded,
      label: 'Align',
    ));
  }
  if (layer.type == DesignLayerType.iconField) {
    tabs.add((
      key: 'icon',
      icon: Icons.emoji_symbols_outlined,
      label: context.l10n.icon,
    ));
  }
  if (layer.type == DesignLayerType.stampGrid) {
    tabs.add((
      key: 'stamps',
      icon: Icons.grid_on_rounded,
      label: context.l10n.stamps,
    ));
    tabs.add((
      key: 'shape',
      icon: Icons.category_outlined,
      label: context.l10n.stampShape,
    ));
    tabs.add((
      key: 'stampIcon',
      icon: Icons.verified_outlined,
      label: context.l10n.stampIcon,
    ));
    tabs.add((
      key: 'emptyIcon',
      icon: Icons.circle_outlined,
      label: context.l10n.emptyStampIcon,
    ));
  }
  if (layer.type == DesignLayerType.qr) {
    tabs.add((
      key: 'qrColor',
      icon: Icons.palette_outlined,
      label: context.l10n.qrColor,
    ));
  } else {
    tabs.add((
      key: 'color',
      icon: Icons.palette_outlined,
      label: layer.type == DesignLayerType.stampGrid
          ? 'Stamp color'
          : context.l10n.color,
    ));
    if (layer.type == DesignLayerType.stampGrid) {
      tabs.add((
        key: 'border',
        icon: Icons.border_color_outlined,
        label: 'Border',
      ));
    }
  }

  tabs.add((key: 'opacity', icon: Icons.opacity_rounded, label: 'Opacity'));
  tabs.add((key: 'rotate', icon: Icons.rotate_right_rounded, label: 'Rotate'));
  tabs.add((
    key: 'lock',
    icon: layer.locked ? Icons.lock_rounded : Icons.lock_open_rounded,
    label: layer.locked ? 'Locked' : 'Lock',
  ));
  tabs.add((key: 'position', icon: Icons.open_with_rounded, label: 'Position'));

  return tabs;
}

String? _styleTabLabel(DesignLayer? layer, String? key, BuildContext context) {
  if (layer == null || key == null) return null;
  for (final tab in _styleTabsForLayer(layer, context)) {
    if (tab.key == key) return tab.label.toUpperCase();
  }
  return null;
}

class _LoyaltyDesignEditorScreenState extends State<LoyaltyDesignEditorScreen> {
  late LoyaltyCardDesign _design;
  String? _selectedId;
  _DockPanel _panel = _DockPanel.none;
  String? _styleSubKey;
  double _menuCenterX = 0;
  final GlobalKey _cardKey = GlobalKey();
  final List<LoyaltyCardDesign> _undo = [];
  final List<LoyaltyCardDesign> _redo = [];
  bool _saving = false;
  bool _publishing = false;
  bool _downloading = false;
  bool _snapGuideX = false;
  bool _snapGuideY = false;
  final _labelCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _stampsCtrl = TextEditingController();
  final _earnDescCtrl = TextEditingController();
  final _rewardCtrl = TextEditingController();
  String _eligibleItemId = '';
  String _eligibleItemName = '';
  String _eligibleCatalogType = '';
  String _rewardItemId = '';
  String _rewardItemName = '';

  DesignLayer? get _selected {
    if (_selectedId == null) return null;
    try {
      return _design.layers.firstWhere((l) => l.id == _selectedId);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _design = widget.design.copy();
    // Unlock stamp grids so they can be moved like other layers.
    for (var i = 0; i < _design.layers.length; i++) {
      if (_design.layers[i].type == DesignLayerType.stampGrid) {
        _design.layers[i] = _design.layers[i].copyWith(locked: false);
      }
    }
    final existing = widget.existingProgram;
    _labelCtrl.text = existing?.label ?? '';
    _descCtrl.text = existing?.description ?? '';
    _stampsCtrl.text = _design.stamps.toString();
    _earnDescCtrl.text = existing?.earnDescription ?? '';
    _eligibleItemId = existing?.eligibleCatalogItemId ?? '';
    _eligibleItemName = existing?.eligibleCatalogItemName ?? '';
    _eligibleCatalogType = existing?.eligibleCatalogType ?? '';
    final rewardId = existing?.rewardCatalogItemId ?? '';
    if (rewardId.isNotEmpty && rewardId != _eligibleItemId) {
      _rewardItemId = rewardId;
      _rewardItemName = existing?.rewardTitle ?? '';
    } else if (rewardId.isNotEmpty &&
        existing?.rewardTitle == _eligibleItemName) {
      _rewardItemId = rewardId;
      _rewardItemName = _eligibleItemName;
    } else {
      _rewardCtrl.text = existing?.rewardTitle ?? '';
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _descCtrl.dispose();
    _stampsCtrl.dispose();
    _earnDescCtrl.dispose();
    _rewardCtrl.dispose();
    super.dispose();
  }

  void _pushUndo() {
    _undo.add(_design.copy());
    if (_undo.length > 40) _undo.removeAt(0);
    _redo.clear();
  }

  void _doUndo() {
    if (_undo.isEmpty) return;
    _redo.add(_design.copy());
    setState(() => _design = _undo.removeLast());
  }

  void _doRedo() {
    if (_redo.isEmpty) return;
    _undo.add(_design.copy());
    setState(() => _design = _redo.removeLast());
  }

  void _updateLayer(
    String id,
    DesignLayer Function(DesignLayer) fn, {
    bool recordUndo = true,
  }) {
    if (recordUndo) _pushUndo();
    setState(() {
      final i = _design.layers.indexWhere((l) => l.id == id);
      if (i >= 0) {
        _design.layers[i] = fn(_design.layers[i]);
        if (_design.layers[i].type == DesignLayerType.stampGrid) {
          final n = int.tryParse(_design.layers[i].text);
          if (n != null) _design.stamps = n.clamp(1, 24);
          if (_design.layers[i].shape.isNotEmpty) {
            _design.stampShape = _design.layers[i].shape;
          }
          if (_design.layers[i].color.isNotEmpty) {
            _design.stampColor = _design.layers[i].color;
          }
          if (_design.layers[i].borderColor.isNotEmpty) {
            _design.stampBorderColor = _design.layers[i].borderColor;
          }
        }
        if (_design.layers[i].fieldKey == 'logo' &&
            _design.layers[i].imageSrc.isNotEmpty) {
          _design.logo = _design.layers[i].imageSrc;
        }
      }
    });
  }

  void _onLayerTap(String id) {
    // Canva-style: first tap selects, second tap edits content.
    if (_selectedId == id) {
      _editSelectedContent();
      return;
    }
    setState(() {
      _selectedId = id;
      _panel = _DockPanel.none;
      _styleSubKey = null;
    });
  }

  void _togglePanel(_DockPanel p) {
    setState(() {
      _panel = _panel == p ? _DockPanel.none : p;
      // Style always opens on its tabs row, never auto-drilled into a
      // control, so the first tap shows the full set of options.
      if (p == _DockPanel.style) _styleSubKey = null;
    });
  }

  void _selectStyleTab(String key) {
    setState(() => _styleSubKey = key);
  }

  Future<void> _pickStampIconDirect(bool filled) async {
    final picked = await pickSingleFile();
    if (picked == null || !picked.hasData) return;
    final b64 = await pickedToBase64(picked);
    final mime = picked.mimeType.startsWith('image/')
        ? picked.mimeType
        : 'image/jpeg';
    final uri = 'data:$mime;base64,$b64';
    _pushUndo();
    setState(() {
      if (filled) {
        _design.stampIcon = uri;
      } else {
        _design.unstampIcon = uri;
      }
    });
  }

  void _captureAnchor(BuildContext c) {
    final box = c.findRenderObject();
    if (box is! RenderBox) return;
    final o = box.localToGlobal(Offset.zero);
    _menuCenterX = o.dx + box.size.width / 2;
  }

  String _panelTitle(_DockPanel p) {
    return switch (p) {
      _DockPanel.add => 'ADD TO CARD',
      _DockPanel.background => 'BACKGROUND',
      _DockPanel.style => 'LAYER STYLE',
      _DockPanel.arrange => 'ARRANGE',
      _DockPanel.more => 'MORE',
      _DockPanel.none => '',
    };
  }

  void _editSelectedContent() {
    final layer = _selected;
    if (layer == null) return;
    switch (layer.type) {
      case DesignLayerType.text:
      case DesignLayerType.iconField:
        _editText(layer);
      case DesignLayerType.logo:
      case DesignLayerType.image:
        _pickImageForLayer(layer);
      case DesignLayerType.qr:
        _editQr(layer);
      case DesignLayerType.stampGrid:
      case DesignLayerType.shape:
      case DesignLayerType.ornament:
        _togglePanel(_DockPanel.style);
    }
  }

  static const _snapThreshold = 0.015;

  void _onLayerDrag(String id, Offset delta) {
    final i = _design.layers.indexWhere((l) => l.id == id);
    if (i < 0 || _design.layers[i].locked) return;
    setState(() {
      final l = _design.layers[i];
      var x = (l.x + delta.dx).clamp(-0.2, 0.95);
      var y = (l.y + delta.dy).clamp(-0.2, 0.95);
      final centerX = x + l.width / 2;
      final centerY = y + l.height / 2;
      final snapX = (centerX - 0.5).abs() < _snapThreshold;
      final snapY = (centerY - 0.5).abs() < _snapThreshold;
      if (snapX) x = 0.5 - l.width / 2;
      if (snapY) y = 0.5 - l.height / 2;
      _snapGuideX = snapX;
      _snapGuideY = snapY;
      _design.layers[i] = l.copyWith(x: x, y: y);
    });
  }

  void _onLayerResize(String id, Offset delta) {
    final i = _design.layers.indexWhere((l) => l.id == id);
    if (i < 0 || _design.layers[i].locked) return;
    setState(() {
      final l = _design.layers[i];
      _snapGuideX = false;
      _snapGuideY = false;
      _design.layers[i] = l.copyWith(
        width: (l.width + delta.dx).clamp(0.05, 1.0),
        height: (l.height + delta.dy).clamp(0.03, 1.0),
      );
    });
  }

  void _clearSnapGuides() {
    if (!_snapGuideX && !_snapGuideY) return;
    setState(() {
      _snapGuideX = false;
      _snapGuideY = false;
    });
  }

  IconData _editIconForSelected(DesignLayer? layer) {
    if (layer != null &&
        (layer.type == DesignLayerType.logo ||
            layer.type == DesignLayerType.image)) {
      return Icons.swap_horiz_rounded;
    }
    return Icons.edit_outlined;
  }

  String _editLabelForSelected(DesignLayer? layer) {
    if (layer != null &&
        (layer.type == DesignLayerType.logo ||
            layer.type == DesignLayerType.image)) {
      return 'Replace';
    }
    return 'Edit';
  }

  Future<void> _editText(DesignLayer layer) async {
    final controller = TextEditingController(text: layer.text);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BarqodyChrome.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SheetHandleThen(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ctx.l10n.editText,
                          style: WaUi.toolsTitleOf(
                            size: 18,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      CircleCloseButton(onTap: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    maxLines: 4,
                    autofocus: true,
                    textDirection: _design.rtl
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: WaUi.body.copyWith(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                    decoration: WaUi.fieldDecoration(
                      hintText: ctx.l10n.enterTextHint,
                    ),
                  ),
                  const SizedBox(height: 20),
                  PillButton(
                    label: ctx.l10n.done,
                    onPressed: () => Navigator.pop(ctx, controller.text),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (result != null) {
      _updateLayer(layer.id, (l) => l.copyWith(text: result));
    }
  }

  Future<void> _editQr(DesignLayer layer) async {
    final controller = TextEditingController(text: layer.qrData);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BarqodyChrome.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SheetHandleThen(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'QR code link',
                          style: WaUi.toolsTitleOf(
                            size: 18,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      CircleCloseButton(onTap: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    style: WaUi.body.copyWith(
                      fontSize: 15,
                      color: Colors.black,
                    ),
                    decoration: WaUi.fieldDecoration(hintText: 'https://…'),
                  ),
                  const SizedBox(height: 20),
                  PillButton(
                    label: ctx.l10n.done,
                    onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (result != null) {
      _updateLayer(layer.id, (l) => l.copyWith(qrData: result));
    }
  }

  Future<void> _pickImageForLayer(DesignLayer layer) async {
    final picked = await pickSingleFile();
    if (picked == null || !picked.hasData) return;
    final b64 = await pickedToBase64(picked);
    final mime = picked.mimeType.startsWith('image/')
        ? picked.mimeType
        : 'image/jpeg';
    final dataUri = 'data:$mime;base64,$b64';
    _updateLayer(layer.id, (l) => l.copyWith(imageSrc: dataUri));
    if (layer.fieldKey == 'logo' || layer.type == DesignLayerType.logo) {
      setState(() => _design.logo = dataUri);
    }
  }

  void _deleteSelected() {
    if (_selectedId == null) return;
    _pushUndo();
    setState(() {
      _design.layers.removeWhere((l) => l.id == _selectedId);
      _selectedId = null;
    });
  }

  void _duplicateSelected() {
    final layer = _selected;
    if (layer == null || layer.locked) return;
    _pushUndo();
    final z = _design.layers.isEmpty
        ? 1
        : _design.layers.map((e) => e.zIndex).reduce((a, b) => a > b ? a : b) +
              1;
    final copy = layer.copyWith(
      id: LoyaltyCardDesign.newId(),
      x: (layer.x + 0.03).clamp(-0.2, 0.9),
      y: (layer.y + 0.03).clamp(-0.2, 0.9),
      zIndex: z,
      locked: false,
    );
    setState(() {
      _design.layers.add(copy);
      _selectedId = copy.id;
    });
  }

  void _moveSelectedZ({required bool forward}) {
    final layer = _selected;
    if (layer == null || layer.locked) return;
    _pushUndo();
    setState(() {
      final sorted = List<DesignLayer>.from(_design.layers)
        ..sort((a, b) => a.zIndex.compareTo(b.zIndex));
      final idx = sorted.indexWhere((l) => l.id == layer.id);
      if (idx < 0) return;
      final swapWith = forward ? idx + 1 : idx - 1;
      if (swapWith < 0 || swapWith >= sorted.length) return;
      final a = sorted[idx];
      final b = sorted[swapWith];
      final az = a.zIndex;
      final iA = _design.layers.indexWhere((l) => l.id == a.id);
      final iB = _design.layers.indexWhere((l) => l.id == b.id);
      if (iA < 0 || iB < 0) return;
      _design.layers[iA] = a.copyWith(zIndex: b.zIndex);
      _design.layers[iB] = b.copyWith(zIndex: az);
    });
  }

  void _clearBackgroundImage() {
    if (_design.backgroundImage.isEmpty) return;
    _pushUndo();
    setState(() => _design.backgroundImage = '');
  }

  Widget _buildBackgroundPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AddSheetTile(
          icon: Icons.palette_outlined,
          label: 'Solid color',
          onTap: () {
            setState(() => _panel = _DockPanel.none);
            _pickBackgroundColor();
          },
        ),
        _AddSheetTile(
          icon: Icons.image_outlined,
          label: 'Photo',
          onTap: () {
            setState(() => _panel = _DockPanel.none);
            _pickBackgroundImage();
          },
        ),
        if (_design.backgroundImage.isNotEmpty)
          _AddSheetTile(
            icon: Icons.hide_image_outlined,
            label: 'Remove',
            onTap: () {
              setState(() => _panel = _DockPanel.none);
              _clearBackgroundImage();
            },
          ),
      ],
    );
  }

  Widget _buildMorePanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AddSheetTile(
          icon: Icons.translate_rounded,
          label: _design.rtl ? 'LTR' : 'RTL',
          onTap: () {
            _pushUndo();
            setState(() {
              _design.rtl = !_design.rtl;
              _panel = _DockPanel.none;
            });
          },
        ),
        _AddSheetTile(
          icon: Icons.download_rounded,
          label: context.l10n.download,
          onTap: () {
            setState(() => _panel = _DockPanel.none);
            _download();
          },
        ),
        _AddSheetTile(
          icon: Icons.public_outlined,
          label: 'Share',
          onTap: () {
            setState(() => _panel = _DockPanel.none);
            _publishTemplate();
          },
        ),
      ],
    );
  }

  Widget _buildArrangePanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AddSheetTile(
          icon: Icons.flip_to_front_rounded,
          label: 'Forward',
          onTap: () {
            _moveSelectedZ(forward: true);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.flip_to_back_rounded,
          label: 'Backward',
          onTap: () {
            _moveSelectedZ(forward: false);
            setState(() => _panel = _DockPanel.none);
          },
        ),
      ],
    );
  }

  void _addLayer(DesignLayerType type) {
    _pushUndo();
    final z = _design.layers.isEmpty
        ? 1
        : _design.layers.map((e) => e.zIndex).reduce((a, b) => a > b ? a : b) +
              1;
    late DesignLayer layer;
    final dark = _isDarkBg;
    switch (type) {
      case DesignLayerType.text:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.text,
          fieldKey: 'custom',
          text: _design.rtl ? 'نص جديد' : context.l10n.newText,
          fontFamily: _design.rtl ? 'cairo' : 'playfair',
          fontSize: 0.04,
          color: dark ? '#FFFFFF' : '#212121',
          x: 0.15,
          y: 0.4,
          width: 0.7,
          height: 0.08,
          zIndex: z,
          bold: true,
        );
      case DesignLayerType.iconField:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.iconField,
          fieldKey: 'custom',
          text: context.l10n.details,
          iconName: 'star',
          fontFamily: _design.rtl ? 'cairo' : 'roboto',
          fontSize: 0.028,
          color: dark ? '#FFFFFF' : '#212121',
          x: 0.3,
          y: 0.5,
          width: 0.4,
          height: 0.12,
          zIndex: z,
        );
      case DesignLayerType.logo:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.logo,
          fieldKey: 'logo',
          color: dark ? '#D4AF37' : '#212121',
          x: 0.35,
          y: 0.08,
          width: 0.3,
          height: 0.14,
          zIndex: z,
          shape: 'circle',
        );
      case DesignLayerType.image:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.image,
          fieldKey: 'photo',
          x: 0.2,
          y: 0.3,
          width: 0.6,
          height: 0.25,
          zIndex: z,
        );
      case DesignLayerType.qr:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.qr,
          fieldKey: 'qr',
          qrData: 'barqody://loyalty/preview',
          qrColor: '#000000',
          x: 0.35,
          y: 0.7,
          width: 0.3,
          height: 0.16,
          zIndex: z,
        );
      case DesignLayerType.shape:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.shape,
          shape: 'divider',
          color: dark ? '#D4AF37' : '#212121',
          x: 0.25,
          y: 0.5,
          width: 0.5,
          height: 0.03,
          zIndex: z,
        );
      case DesignLayerType.ornament:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.ornament,
          shape: 'diamond',
          color: dark ? '#D4AF37' : '#212121',
          x: 0.45,
          y: 0.5,
          width: 0.1,
          height: 0.06,
          zIndex: z,
        );
      case DesignLayerType.stampGrid:
        layer = DesignLayer(
          id: LoyaltyCardDesign.newId(),
          type: DesignLayerType.stampGrid,
          fieldKey: 'stampGrid',
          text: _design.stamps.toString(),
          shape: _design.stampShape,
          color: _design.stampColor,
          borderColor: _design.stampBorderColor,
          x: 0.12,
          y: 0.35,
          width: 0.76,
          height: 0.35,
          zIndex: z,
          locked: false,
        );
    }
    setState(() {
      _design.layers.add(layer);
      _selectedId = layer.id;
    });
    if (type == DesignLayerType.logo || type == DesignLayerType.image) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickImageForLayer(layer);
      });
    }
  }

  bool get _isDarkBg {
    final c = designColorFromHex(
      _design.backgroundColor,
      fallback: Colors.black,
    );
    return c.computeLuminance() < 0.45;
  }

  Future<void> _pickBackgroundColor() async {
    final picked = await showDesignColorPicker(
      context,
      title: context.l10n.backgroundColor,
      initialHex: _design.backgroundColor,
    );
    if (picked == null || !mounted) return;
    _pushUndo();
    setState(() {
      _design.backgroundColor = picked;
      if (_design.backgroundImage.isNotEmpty) {
        _design.backgroundImage = '';
      }
    });
  }

  Future<void> _pickBackgroundImage() async {
    final picked = await pickSingleFile();
    if (picked == null || !picked.hasData) return;
    final b64 = await pickedToBase64(picked);
    final mime = picked.mimeType.startsWith('image/')
        ? picked.mimeType
        : 'image/jpeg';
    _pushUndo();
    setState(() => _design.backgroundImage = 'data:$mime;base64,$b64');
  }

  Widget _buildAddPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AddSheetTile(
          icon: Icons.text_fields_rounded,
          label: context.l10n.textLabel,
          onTap: () {
            _addLayer(DesignLayerType.text);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.calendar_today_outlined,
          label: context.l10n.infoFieldIconText,
          onTap: () {
            _addLayer(DesignLayerType.iconField);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.image_outlined,
          label: context.l10n.logo,
          onTap: () {
            _addLayer(DesignLayerType.logo);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.photo_outlined,
          label: context.l10n.photo,
          onTap: () {
            _addLayer(DesignLayerType.image);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.grid_view_rounded,
          label: context.l10n.stampCard,
          onTap: () {
            _addLayer(DesignLayerType.stampGrid);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.qr_code_2,
          label: context.l10n.qrCode,
          onTap: () {
            _addLayer(DesignLayerType.qr);
            setState(() => _panel = _DockPanel.none);
          },
        ),
        _AddSheetTile(
          icon: Icons.horizontal_rule,
          label: context.l10n.divider,
          onTap: () {
            _addLayer(DesignLayerType.shape);
            setState(() => _panel = _DockPanel.none);
          },
        ),
      ],
    );
  }

  Widget? _buildStylePanel() {
    final layer = _selected;
    if (layer == null) return null;
    return _LoyaltyLayerStyleSheet(
      key: ValueKey('style_${layer.id}'),
      layer: layer,
      stamps: _design.stamps,
      stampIcon: _design.stampIcon,
      unstampIcon: _design.unstampIcon,
      activeKey: _styleSubKey ?? _defaultStyleKey(layer),
      onChanged: (updated) {
        // Style sheet already holds local UI state; avoid undo-spam on sliders.
        _updateLayer(layer.id, (_) => updated, recordUndo: false);
      },
      onStampsChanged: (n) {
        // Don't push undo every slider tick — canvas updates live.
        setState(() {
          _design.syncStampCount(n);
          _stampsCtrl.text = n.toString();
        });
      },
      onPickStampIcon: _pickStampIconDirect,
    );
  }

  Widget _buildToolbarRow(
    DesignLayer? selected,
    _DockPanel effectivePanel,
    bool busy,
  ) {
    if (selected == null) {
      return SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          children: [
            Builder(
              builder: (bc) => _ToolChip(
                icon: Icons.add_rounded,
                label: 'Add',
                selected: effectivePanel == _DockPanel.add,
                onTap: busy
                    ? null
                    : () {
                        _captureAnchor(bc);
                        _togglePanel(_DockPanel.add);
                      },
              ),
            ),
            Builder(
              builder: (bc) => _ToolChip(
                icon: Icons.wallpaper_outlined,
                label: 'Background',
                selected: effectivePanel == _DockPanel.background,
                onTap: busy
                    ? null
                    : () {
                        _captureAnchor(bc);
                        _togglePanel(_DockPanel.background);
                      },
              ),
            ),
            _ToolChip(
              icon: Icons.card_giftcard_outlined,
              label: 'Program',
              onTap: busy ? null : _showProgramMeta,
            ),
            Builder(
              builder: (bc) => _ToolChip(
                icon: Icons.more_horiz_rounded,
                label: 'More',
                selected: effectivePanel == _DockPanel.more,
                onTap: busy
                    ? null
                    : () {
                        _captureAnchor(bc);
                        _togglePanel(_DockPanel.more);
                      },
              ),
            ),
          ],
        ),
      );
    }

    if (effectivePanel == _DockPanel.style) {
      return SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          children: [
            _ToolChip(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onTap: busy ? null : () => _togglePanel(_DockPanel.style),
            ),
            ..._styleTabsForLayer(selected, context).map((tab) {
              final isDirect = _styleDirectActionKeys.contains(tab.key);
              return _ToolChip(
                icon: tab.icon,
                label: tab.label,
                selected: _styleSubKey == tab.key,
                onTap: busy
                    ? null
                    : () {
                        switch (tab.key) {
                          case 'stampIcon':
                            _pickStampIconDirect(true);
                          case 'emptyIcon':
                            _pickStampIconDirect(false);
                          case 'lock':
                            _updateLayer(
                              selected.id,
                              (l) => l.copyWith(locked: !l.locked),
                            );
                          default:
                            if (!isDirect) _selectStyleTab(tab.key);
                        }
                      },
              );
            }),
          ],
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        children: [
          _ToolChip(
            icon: _editIconForSelected(selected),
            label: _editLabelForSelected(selected),
            onTap: busy ? null : _editSelectedContent,
            emphasized: true,
          ),
          _ToolChip(
            icon: Icons.palette_outlined,
            label: 'Style',
            selected: effectivePanel == _DockPanel.style,
            onTap: busy ? null : () => _togglePanel(_DockPanel.style),
          ),
          _ToolChip(
            icon: Icons.copy_rounded,
            label: 'Duplicate',
            onTap: busy ? null : _duplicateSelected,
          ),
          Builder(
            builder: (bc) => _ToolChip(
              icon: Icons.layers_outlined,
              label: 'Arrange',
              selected: effectivePanel == _DockPanel.arrange,
              onTap: busy
                  ? null
                  : () {
                      _captureAnchor(bc);
                      _togglePanel(_DockPanel.arrange);
                    },
            ),
          ),
          _ToolChip(
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            onTap: busy ? null : _deleteSelected,
            danger: true,
          ),
        ],
      ),
    );
  }

  List<_CatOpt>? _catalogOptions;

  Future<List<_CatOpt>?> _fetchCatalogOptions() async {
    final profile = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).profile;
    final links = profile.socialLinks;
    final options = <_CatOpt>[];
    final seen = <String>{};
    for (final link in links) {
      if (!link.isCatalogLink) continue;
      var type = (link.catalogType ?? '').trim().toLowerCase();
      if (type.isEmpty) type = 'menu';
      for (final item in link.catalogItems ?? const <CatalogItem>[]) {
        if (item.id.isEmpty || item.name.trim().isEmpty) continue;
        if (!item.isActive || !seen.add(item.id)) continue;
        options.add((
          id: item.id,
          name: item.name,
          type: type,
          image: item.imageUrl,
          price: item.hasConfiguration
              ? 'From ${formatMoney(item.startingPrice, currency: profile.currency)}'
              : formatMoney(
                  item.displayPrice,
                  currency: profile.currency,
                  freeLabel: 'Free',
                ),
          category: item.category,
        ));
      }
    }
    return options;
  }

  Future<void> _pickEligibleCatalogItem({bool forReward = false}) async {
    final options = _catalogOptions ?? await _fetchCatalogOptions();
    if (!mounted) return;
    if (options == null) {
      showAppToast(
        context,
        'Could not load your catalog items.',
        kind: AppToastKind.error,
      );
      return;
    }
    _catalogOptions = options;
    if (options.isEmpty) return;
    final picked = await showModalBottomSheet<_CatOpt>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BarqodyChrome.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) => _CatalogPickerSheet(
        options: options,
        selectedId: forReward ? _rewardItemId : _eligibleItemId,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (forReward) {
        _rewardItemId = picked.id;
        _rewardItemName = picked.name;
        return;
      }
      _eligibleItemId = picked.id;
      _eligibleItemName = picked.name;
      _eligibleCatalogType = picked.type;
    });
  }

  bool get _rewardMissing =>
      _rewardItemId.trim().isEmpty && _rewardCtrl.text.trim().isEmpty;

  Future<bool> _showProgramMeta({bool goLive = false}) async {
    var confirmed = false;
    _stampsCtrl.text = _design.stamps.toString();
    var showErrors = false;
    var closed = false;
    StateSetter? sheetSet;
    var rewardByItem =
        _rewardItemId.isNotEmpty || _rewardCtrl.text.trim().isEmpty;
    _fetchCatalogOptions().then((o) {
      if (o == null) return;
      _catalogOptions = o;
      if (o.isEmpty && _rewardItemId.isEmpty) rewardByItem = false;
      if (!closed) sheetSet?.call(() {});
    });
    await Navigator.of(context).push<void>(
      AppPageRoute(
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setSheet) {
              sheetSet = setSheet;
              final noCatalog =
                  _catalogOptions != null && _catalogOptions!.isEmpty;
              Widget label(String text) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  text,
                  style: WaUi.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: BarqodyChrome.secondaryText,
                  ),
                ),
              );
              Widget error(String text) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  text,
                  style: WaUi.body.copyWith(
                    fontSize: 12,
                    color: const Color(0xFFB42318),
                  ),
                ),
              );
              final textStyle = WaUi.body.copyWith(
                fontSize: 15,
                color: Colors.black,
              );
              return Scaffold(
                backgroundColor: BarqodyChrome.scaffold,
                body: SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          6,
                          16,
                          BarqodyChrome.titleContentGap,
                        ),
                        child: SizedBox(
                          height: 44,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'Program details',
                                style: WaUi.toolsTitleOf(
                                  size: 20,
                                  weight: FontWeight.w700,
                                  color: Colors.black,
                                  height: 1.1,
                                ),
                              ),
                              Row(children: [const CircleBackButton()]),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              label('PROGRAM NAME'),
                              TextField(
                                controller: _labelCtrl,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                style: textStyle,
                                decoration: WaUi.fieldDecoration(
                                  hintText: ctx.l10n.egCoffeeClub,
                                ),
                              ),
                              const SizedBox(height: 16),
                              label('REWARD CUSTOMERS GET'),
                              Row(
                                children: [
                                  _ModeChip(
                                    label: 'Catalog item',
                                    selected: rewardByItem && !noCatalog,
                                    enabled: !noCatalog,
                                    onTap: () => setSheet(() {
                                      rewardByItem = true;
                                      _rewardCtrl.clear();
                                    }),
                                  ),
                                  const SizedBox(width: 8),
                                  _ModeChip(
                                    label: 'Write it',
                                    selected: !rewardByItem || noCatalog,
                                    enabled: true,
                                    onTap: () => setSheet(() {
                                      rewardByItem = false;
                                      _rewardItemId = '';
                                      _rewardItemName = '';
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (rewardByItem && !noCatalog)
                                _CatalogPickerRow(
                                  text: _rewardItemId.isNotEmpty
                                      ? _rewardItemName
                                      : 'Choose the reward item',
                                  filled: _rewardItemId.isNotEmpty,
                                  enabled: !noCatalog,
                                  onTap: () async {
                                    await _pickEligibleCatalogItem(
                                      forReward: true,
                                    );
                                    setSheet(() {});
                                  },
                                  onClear: () {
                                    setState(() {
                                      _rewardItemId = '';
                                      _rewardItemName = '';
                                    });
                                    setSheet(() {});
                                  },
                                )
                              else
                                TextField(
                                  controller: _rewardCtrl,
                                  maxLines: 2,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  style: textStyle,
                                  decoration: WaUi.fieldDecoration(
                                    hintText: 'e.g. Free coffee + cake',
                                  ),
                                  onChanged: (_) => setSheet(() {}),
                                ),
                              if (showErrors && _rewardMissing)
                                error(
                                  rewardByItem && !noCatalog
                                      ? 'Choose the reward item.'
                                      : 'Write what the customer gets.',
                                ),
                              const SizedBox(height: 16),
                              label('AUTO STAMP ON BUYING (OPTIONAL)'),
                              _CatalogPickerRow(
                                text: _eligibleItemId.isNotEmpty
                                    ? _eligibleItemName
                                    : 'Choose a catalog item',
                                filled: _eligibleItemId.isNotEmpty,
                                enabled: !noCatalog,
                                onTap: () async {
                                  await _pickEligibleCatalogItem();
                                  setSheet(() {});
                                },
                                onClear: () {
                                  setState(() {
                                    _eligibleItemId = '';
                                    _eligibleItemName = '';
                                    _eligibleCatalogType = '';
                                  });
                                  setSheet(() {});
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  noCatalog
                                      ? 'No catalog items yet. Add items in your menu, products or services to use this.'
                                      : 'Customers who buy this item join the card and get a stamp automatically.',
                                  style: WaUi.body.copyWith(
                                    fontSize: 12,
                                    color: BarqodyChrome.secondaryText,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        decoration: const BoxDecoration(
                          color: BarqodyChrome.scaffold,
                          border: Border(
                            top: BorderSide(color: BarqodyChrome.divider),
                          ),
                        ),
                        child: PillButton(
                          label: goLive ? 'Go Live' : ctx.l10n.done,
                          onPressed: () {
                            if (_rewardMissing) {
                              setSheet(() => showErrors = true);
                              return;
                            }
                            confirmed = true;
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
    closed = true;
    setState(() {});
    return confirmed;
  }

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final name = 'loyalty_${_design.templateId}';
      final ok = await BusinessCardExportHelper.savePng(
        _cardKey,
        fileName: name,
      );
      if (!mounted) return;
      showAppToastMessenger(
        messenger,
        ok ? context.l10n.savedToGallery : context.l10n.couldNotSave,
        kind: ok ? AppToastKind.success : AppToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Map<String, dynamic> _programBody() {
    final title = _design.titleText.isNotEmpty
        ? _design.titleText
        : (_labelCtrl.text.trim().isNotEmpty
              ? _labelCtrl.text.trim()
              : 'Loyalty Rewards');
    final theme = RewardTheme(
      cardBackgroundColor: designColorFromHex(_design.backgroundColor),
      cardTextColor: Colors.white,
      stampColor: designColorFromHex(_design.stampColor),
      stampBorderColor: designColorFromHex(_design.stampBorderColor),
      screenBackgroundColor: const Color(0xFFF0F2F5),
      screenTextColor: Colors.black,
    );
    return {
      'label': _labelCtrl.text.trim().isNotEmpty
          ? _labelCtrl.text.trim()
          : title,
      'title': title,
      'description': _descCtrl.text.trim(),
      'stamps': _design.stamps,
      'theme': theme.toJson(),
      'design': _design.toJson(),
      if (_design.logo.isNotEmpty) 'logo': _design.logo,
      if (_design.stampIcon.isNotEmpty) 'stampIcon': _design.stampIcon,
      if (_design.unstampIcon.isNotEmpty) 'unstampIcon': _design.unstampIcon,
      'eligibleCatalogItemId': _eligibleItemId,
      'eligibleCatalogItemName': _eligibleItemName,
      'eligibleCatalogType': _eligibleCatalogType,
      'earnDescription': _eligibleItemId.isNotEmpty
          ? _earnDescCtrl.text.trim()
          : (_earnDescCtrl.text.trim().isNotEmpty
                ? _earnDescCtrl.text.trim()
                : 'Earn a stamp with every purchase'),
      'rewardCatalogItemId': _rewardItemId,
      'rewardTitle': _rewardItemId.isNotEmpty
          ? _rewardItemName
          : (_rewardCtrl.text.trim().isNotEmpty
                ? _rewardCtrl.text.trim()
                : title),
    };
  }

  /// Saves stamp card as a business program.
  /// Draft → Inactive tab. Go Live → Active tab (customers can earn stamps).
  /// Community share is separate: [_publishTemplate] / More → Share to Community.
  Future<void> _saveProgram({bool asDraft = false}) async {
    if (_saving || _publishing) return;
    if (_design.stamps < 1) {
      showAppToast(
        context,
        context.l10n.pleaseEnterAValidNumberOfStamps,
        kind: AppToastKind.info,
      );
      return;
    }
    if (!asDraft) {
      final ok = await _showProgramMeta(goLive: true);
      if (!mounted || !ok) return;
    }
    setState(() => _saving = true);
    _design.isDraft = asDraft;
    final body = _programBody();
    body['isActive'] = !asDraft;
    final repo = RewardRepo();
    late ApiResponse res;
    final id = widget.existingProgramId;
    if (id != null && id.isNotEmpty) {
      res = await repo.updateProgram(id, body);
    } else {
      res = await repo.createProgram(body);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      final isNewProgram =
          widget.existingProgramId == null || widget.existingProgramId!.isEmpty;
      if (isNewProgram && !asDraft) {
        final share = await Navigator.of(context).push<bool>(
          AppPageRoute(builder: (_) => const LoyaltyProgramSuccessScreen()),
        );
        if (share == true && mounted) {
          await _publishTemplate();
        }
      } else {
        showAppToast(
          context,
          asDraft
              ? 'Saved as draft. Find it under Inactive.'
              : 'Program is live for your customers.',
          kind: AppToastKind.success,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } else {
      showAppToast(
        context,
        res.message ?? context.l10n.failedToSave,
        kind: AppToastKind.error,
      );
    }
  }

  Future<void> _publishTemplate() async {
    final nameCtrl = TextEditingController(
      text: _design.titleText.isNotEmpty
          ? _design.titleText
          : context.l10n.myLoyaltyTemplate,
    );
    final descCtrl = TextEditingController(text: _descCtrl.text);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BarqodyChrome.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: SheetHandleThen(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Share to Community',
                          style: WaUi.toolsTitleOf(
                            size: 18,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      CircleCloseButton(onTap: () => Navigator.pop(ctx, false)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Share this design so other businesses can use it as a template. This does not make your program live.',
                    style: WaUi.body.copyWith(
                      fontSize: 13,
                      color: BarqodyChrome.secondaryText,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameCtrl,
                    style: WaUi.body.copyWith(
                      fontSize: 15,
                      color: Colors.black,
                    ),
                    decoration: WaUi.fieldDecoration(
                      hintText: ctx.l10n.templateName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    style: WaUi.body.copyWith(
                      fontSize: 15,
                      color: Colors.black,
                    ),
                    decoration: WaUi.fieldDecoration(
                      hintText: ctx.l10n.descriptionOptional,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PillButton(
                    label: 'Share to Community',
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                  const SizedBox(height: 10),
                  PillButton(
                    label: ctx.l10n.cancel,
                    filled: false,
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (confirmed != true || !mounted) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      showAppToast(
        context,
        context.l10n.nameIsRequired,
        kind: AppToastKind.warning,
      );
      return;
    }
    setState(() => _publishing = true);
    final res = await RewardRepo().publishLoyaltyTemplate({
      'name': name,
      'description': descCtrl.text.trim(),
      'category': _design.category,
      'locale': _design.locale,
      'rtl': _design.rtl,
      'previewColor': _design.backgroundColor,
      'accentColor': _design.stampColor,
      'design': _design.toJson(),
    });
    if (!mounted) return;
    setState(() => _publishing = false);
    showAppToast(
      context,
      res.success
          ? context.l10n.templatePublishedOthersCanUse
          : (res.message ?? context.l10n.failedToSave),
      kind: res.success ? AppToastKind.success : AppToastKind.error,
    );
  }

  Future<void> _confirmExit() async {
    if (_saving || _publishing) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave this card?'),
        content: const Text(
          'Save your work as a draft, or discard the changes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('edit'),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('discard'),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('draft'),
            child: const Text('Save draft'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'discard') {
      Navigator.of(context).pop();
    } else if (choice == 'draft') {
      await _saveProgram(asDraft: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final busy = _saving || _publishing;
    // Style/Arrange only make sense with a layer selected; Add/Background/
    // More only without one — drop a stale panel if the selection changed.
    final needsSelection =
        _panel == _DockPanel.style || _panel == _DockPanel.arrange;
    final needsNoSelection =
        _panel == _DockPanel.add ||
        _panel == _DockPanel.background ||
        _panel == _DockPanel.more;
    final effectivePanel =
        (needsSelection && selected == null) ||
            (needsNoSelection && selected != null)
        ? _DockPanel.none
        : _panel;

    final showPanel =
        (effectivePanel != _DockPanel.none &&
            effectivePanel != _DockPanel.style) ||
        (effectivePanel == _DockPanel.style && _styleSubKey != null);
    final panelTitle = effectivePanel == _DockPanel.style
        ? (_styleTabLabel(selected, _styleSubKey, context) ?? 'Style')
              .toUpperCase()
        : _panelTitle(effectivePanel);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: BarqodyChrome.scaffold,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  6,
                  16,
                  BarqodyChrome.titleContentGap,
                ),
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        'Customize Card',
                        textAlign: TextAlign.center,
                        style: WaUi.toolsTitleOf(
                          size: 20,
                          weight: FontWeight.w700,
                          color: Colors.black,
                          height: 1.1,
                        ),
                      ),
                      Row(
                        children: [
                          CircleBackButton(onTap: _confirmExit),
                          const Spacer(),
                          _GoLiveChip(
                            label: _saving && !_publishing
                                ? 'Going live…'
                                : 'Go Live',
                            enabled: !busy,
                            onTap: () => _saveProgram(asDraft: false),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  color: const Color(0xFFF5F5F5),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Row(
                          children: [
                            _CircleIconBtn(
                              tooltip: context.l10n.undo,
                              icon: Icons.undo_rounded,
                              onTap: _undo.isEmpty || busy ? null : _doUndo,
                            ),
                            const SizedBox(width: 6),
                            _CircleIconBtn(
                              tooltip: context.l10n.redo,
                              icon: Icons.redo_rounded,
                              onTap: _redo.isEmpty || busy ? null : _doRedo,
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: GestureDetector(
                              onTap: () => setState(() {
                                _selectedId = null;
                                _panel = _DockPanel.none;
                              }),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.08,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: RepaintBoundary(
                                    key: _cardKey,
                                    child: LoyaltyCardDesignRenderer(
                                      design: _design,
                                      interactive: true,
                                      selectedLayerId: _selectedId,
                                      onLayerTap: _onLayerTap,
                                      onLayerDrag: _onLayerDrag,
                                      onLayerDragEnd: _clearSnapGuides,
                                      onLayerResize: _onLayerResize,
                                      snapGuideX: _snapGuideX,
                                      snapGuideY: _snapGuideY,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // CapCut-style: the picked tool's controls dock here, right
                      // above the toolbar, so the card canvas stays visible —
                      // never a full sheet hiding it.
                      if (showPanel)
                        Positioned(
                          left: effectivePanel == _DockPanel.style
                              ? 12
                              : (_menuCenterX - 120).clamp(
                                  8.0,
                                  MediaQuery.of(context).size.width - 248,
                                ),
                          right: effectivePanel == _DockPanel.style ? 12 : null,
                          bottom: 10,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: 272,
                                maxWidth: effectivePanel == _DockPanel.style
                                    ? double.infinity
                                    : 240,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFBFBFB),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: BarqodyChrome.divider,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.14,
                                      ),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (effectivePanel == _DockPanel.style)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          18,
                                          10,
                                          10,
                                          2,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                panelTitle,
                                                style: WaUi.body.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.4,
                                                  color: BarqodyChrome
                                                      .secondaryText,
                                                ),
                                              ),
                                            ),
                                            _DoneCheck(
                                              size: 32,
                                              onTap: () => setState(() {
                                                _panel = _DockPanel.none;
                                                _styleSubKey = null;
                                              }),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Flexible(
                                      child: SingleChildScrollView(
                                        padding:
                                            effectivePanel == _DockPanel.style
                                            ? const EdgeInsets.fromLTRB(
                                                8,
                                                4,
                                                8,
                                                16,
                                              )
                                            : const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 6,
                                              ),
                                        child: switch (effectivePanel) {
                                          _DockPanel.add => _buildAddPanel(),
                                          _DockPanel.background =>
                                            _buildBackgroundPanel(),
                                          _DockPanel.style =>
                                            _buildStylePanel() ??
                                                const SizedBox(),
                                          _DockPanel.more => _buildMorePanel(),
                                          _DockPanel.arrange =>
                                            _buildArrangePanel(),
                                          _ => const SizedBox(),
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // CapCut / Canva style dock: canvas tools OR layer tools.
              Container(
                decoration: const BoxDecoration(
                  color: BarqodyChrome.scaffold,
                  border: Border(top: BorderSide(color: BarqodyChrome.divider)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected != null && !showPanel)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Editing layer',
                                style: WaUi.body.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: BarqodyChrome.secondaryText,
                                ),
                              ),
                            ),
                            _DoneCheck(
                              size: 36,
                              onTap: () => setState(() {
                                _selectedId = null;
                                _panel = _DockPanel.none;
                                _styleSubKey = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                    _buildToolbarRow(selected, effectivePanel, busy),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _CircleIconBtn({required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: BarqodyChrome.circleBtn,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: Icon(
                icon,
                size: 20,
                color: onTap == null
                    ? BarqodyChrome.secondaryText
                    : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool emphasized;
  final bool danger;
  final bool selected;

  const _ToolChip({
    required this.icon,
    required this.label,
    this.onTap,
    this.emphasized = false,
    this.danger = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    // A soft resting circle gives the icon a clear tap target and silhouette
    // (a bare icon on white reads as unfinished); it fills solid black only
    // once the tool is active, matching CapCut's dock feel in our own
    // black/white palette.
    final iconColor = danger
        ? const Color(0xFFB42318)
        : selected
        ? Colors.white
        : emphasized
        ? Colors.black
        : const Color(0xFF3A3A3A);
    final circleColor = danger
        ? const Color(0xFFFCE8E6)
        : selected
        ? Colors.black
        : const Color(0xFFF3F3F4);
    final labelColor = danger
        ? const Color(0xFFB42318)
        : selected || emphasized
        ? Colors.black
        : const Color(0xFF8E8E8E);

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          width: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 21, color: iconColor),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WaUi.body.copyWith(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: labelColor,
                    height: 1.1,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlignChip extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _AlignChip({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.black : BarqodyChrome.fieldFill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 48,
          height: 40,
          child: Icon(
            icon,
            size: 20,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}

/// Numeric percentage input (0-100%) mirroring a layer's normalized
/// x/y/width/height, so users can type an exact value instead of only
/// dragging a slider or the canvas handle.
class _PercentField extends StatefulWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _PercentField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  State<_PercentField> createState() => _PercentFieldState();
}

class _PercentFieldState extends State<_PercentField> {
  late final TextEditingController _ctrl;
  final _focus = FocusNode();

  String _fmt(double v) => (v * 100).round().toString();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
    _focus.addListener(() {
      if (_focus.hasFocus) {
        // Select the whole value on focus, so typing replaces it instead
        // of appending — tapping a number field to retype is the norm.
        _ctrl.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _ctrl.text.length,
        );
      } else {
        _ctrl.text = _fmt(widget.value);
      }
    });
  }

  @override
  void didUpdateWidget(covariant _PercentField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && old.value != widget.value) {
      _ctrl.text = _fmt(widget.value);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: WaUi.body.copyWith(fontSize: 14, color: Colors.black),
      decoration: WaUi.fieldDecoration(hintText: widget.label).copyWith(
        prefixText: '${widget.label}  ',
        suffixText: '%',
        isDense: true,
      ),
      onChanged: (v) {
        final n = int.tryParse(v);
        if (n != null) widget.onChanged((n / 100).clamp(-0.2, 1.0));
      },
    );
  }
}

class _AddSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AddSheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 21, color: const Color(0xFF2A2A2A)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WaUi.body.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF222222),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoyaltyLayerStyleSheet extends StatefulWidget {
  final DesignLayer layer;
  final int stamps;
  final String stampIcon;
  final String unstampIcon;
  final ValueChanged<DesignLayer> onChanged;
  final ValueChanged<int> onStampsChanged;
  final Future<void> Function(bool filled) onPickStampIcon;
  final String activeKey;

  const _LoyaltyLayerStyleSheet({
    super.key,
    required this.layer,
    required this.stamps,
    required this.stampIcon,
    required this.unstampIcon,
    required this.onChanged,
    required this.onStampsChanged,
    required this.onPickStampIcon,
    required this.activeKey,
  });

  @override
  State<_LoyaltyLayerStyleSheet> createState() =>
      _LoyaltyLayerStyleSheetState();
}

class _LoyaltyLayerStyleSheetState extends State<_LoyaltyLayerStyleSheet> {
  late DesignLayer _layer;
  late int _stamps;

  static const _icons = [
    'calendar',
    'clock',
    'location',
    'person',
    'phone',
    'email',
    'link',
  ];

  @override
  void initState() {
    super.initState();
    _layer = widget.layer.copyWith();
    _stamps = widget.stamps.clamp(1, 24);
  }

  void _apply(DesignLayer next) {
    setState(() => _layer = next);
    widget.onChanged(next);
  }

  void _setStamps(int n) {
    final count = n.clamp(1, 24);
    setState(() {
      _stamps = count;
      _layer = _layer.copyWith(text: count.toString());
    });
    widget.onStampsChanged(count);
  }

  List<_StyleEntry> _entries(BuildContext context) {
    final entries = <_StyleEntry>[];

    if (_layer.type == DesignLayerType.text ||
        _layer.type == DesignLayerType.iconField) {
      entries.add(
        _StyleEntry(
          key: 'font',
          icon: Icons.font_download_outlined,
          label: 'Font',
          builder: () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: kDesignFonts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    final f = kDesignFonts[i];
                    final current = designFontKnown(_layer.fontFamily)
                        ? _layer.fontFamily
                        : 'cairo';
                    final selected = f.id == current;
                    return ChoiceChip(
                      label: Text(
                        f.label,
                        style: designFontStyle(
                          family: f.id,
                          fontSize: 15,
                          color: selected ? Colors.white : Colors.black,
                        ),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: Colors.black,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: selected
                            ? Colors.black
                            : const Color(0xFFE2E2E2),
                      ),
                      shape: const StadiumBorder(),
                      onSelected: (_) =>
                          _apply(_layer.copyWith(fontFamily: f.id)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Preview: The quick brown fox',
                style: designFontStyle(
                  family: designFontKnown(_layer.fontFamily)
                      ? _layer.fontFamily
                      : 'cairo',
                  fontSize: 17,
                  color: Colors.black,
                  bold: _layer.bold,
                  italic: _layer.italic,
                ),
              ),
            ],
          ),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'size',
          icon: Icons.format_size_rounded,
          label: 'Size',
          builder: () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${(_layer.fontSize * 100).toStringAsFixed(0)}%',
                style: WaUi.label,
              ),
              Slider(
                value: _layer.fontSize.clamp(0.018, 0.12),
                min: 0.018,
                max: 0.12,
                onChanged: (v) => _apply(_layer.copyWith(fontSize: v)),
              ),
            ],
          ),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'textStyle',
          icon: Icons.format_bold_rounded,
          label: 'Style',
          builder: () => Row(
            children: [
              FilterChip(
                label: Text(context.l10n.bold),
                selected: _layer.bold,
                onSelected: (v) => _apply(_layer.copyWith(bold: v)),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(context.l10n.italic),
                selected: _layer.italic,
                onSelected: (v) => _apply(_layer.copyWith(italic: v)),
              ),
            ],
          ),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'align',
          icon: Icons.format_align_center_rounded,
          label: 'Align',
          builder: () => Row(
            children: [
              _AlignChip(
                icon: Icons.format_align_left_rounded,
                selected: _layer.align == DesignTextAlign.left,
                onTap: () =>
                    _apply(_layer.copyWith(align: DesignTextAlign.left)),
              ),
              const SizedBox(width: 8),
              _AlignChip(
                icon: Icons.format_align_center_rounded,
                selected: _layer.align == DesignTextAlign.center,
                onTap: () =>
                    _apply(_layer.copyWith(align: DesignTextAlign.center)),
              ),
              const SizedBox(width: 8),
              _AlignChip(
                icon: Icons.format_align_right_rounded,
                selected: _layer.align == DesignTextAlign.right,
                onTap: () =>
                    _apply(_layer.copyWith(align: DesignTextAlign.right)),
              ),
            ],
          ),
        ),
      );
    }

    if (_layer.type == DesignLayerType.iconField) {
      entries.add(
        _StyleEntry(
          key: 'icon',
          icon: Icons.emoji_symbols_outlined,
          label: context.l10n.icon,
          builder: () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _icons.map((name) {
              return ChoiceChip(
                avatar: Icon(designIconData(name), size: 16),
                label: Text(name),
                selected: _layer.iconName == name,
                onSelected: (_) => _apply(_layer.copyWith(iconName: name)),
              );
            }).toList(),
          ),
        ),
      );
    }

    if (_layer.type == DesignLayerType.stampGrid) {
      entries.add(
        _StyleEntry(
          key: 'stamps',
          icon: Icons.grid_on_rounded,
          label: context.l10n.stamps,
          builder: () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$_stamps', style: WaUi.label),
              Slider(
                value: _stamps.toDouble(),
                min: 1,
                max: 24,
                divisions: 23,
                label: '$_stamps',
                onChanged: (v) => _setStamps(v.round()),
              ),
            ],
          ),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'shape',
          icon: Icons.category_outlined,
          label: context.l10n.stampShape,
          builder: () => Row(
            children: [
              ChoiceChip(
                label: Text(context.l10n.circle),
                selected: _layer.shape == 'circle',
                onSelected: (_) => _apply(_layer.copyWith(shape: 'circle')),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(context.l10n.square),
                selected: _layer.shape == 'square',
                onSelected: (_) => _apply(_layer.copyWith(shape: 'square')),
              ),
            ],
          ),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'stampIcon',
          icon: Icons.verified_outlined,
          label: context.l10n.stampIcon,
          directAction: () => widget.onPickStampIcon(true),
        ),
      );

      entries.add(
        _StyleEntry(
          key: 'emptyIcon',
          icon: Icons.circle_outlined,
          label: context.l10n.emptyStampIcon,
          directAction: () => widget.onPickStampIcon(false),
        ),
      );
    }

    if (_layer.type == DesignLayerType.qr) {
      entries.add(
        _StyleEntry(
          key: 'qrColor',
          icon: Icons.palette_outlined,
          label: context.l10n.qrColor,
          builder: () => DesignColorSwatchRow(
            selectedHex: _layer.qrColor,
            pickerTitle: context.l10n.qrColor,
            onChanged: (hex) => _apply(_layer.copyWith(qrColor: hex)),
          ),
        ),
      );
    } else {
      entries.add(
        _StyleEntry(
          key: 'color',
          icon: Icons.palette_outlined,
          label: _layer.type == DesignLayerType.stampGrid
              ? 'Stamp color'
              : context.l10n.color,
          builder: () => DesignColorSwatchRow(
            selectedHex: _layer.color,
            pickerTitle: context.l10n.color,
            onChanged: (hex) => _apply(_layer.copyWith(color: hex)),
          ),
        ),
      );

      if (_layer.type == DesignLayerType.stampGrid) {
        entries.add(
          _StyleEntry(
            key: 'border',
            icon: Icons.border_color_outlined,
            label: 'Border',
            builder: () => DesignColorSwatchRow(
              selectedHex: _layer.borderColor,
              pickerTitle: 'Stamp border',
              onChanged: (hex) => _apply(_layer.copyWith(borderColor: hex)),
            ),
          ),
        );
      }
    }

    entries.add(
      _StyleEntry(
        key: 'opacity',
        icon: Icons.opacity_rounded,
        label: 'Opacity',
        builder: () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${(_layer.opacity * 100).round()}%', style: WaUi.label),
            Slider(
              value: _layer.opacity.clamp(0.1, 1.0),
              min: 0.1,
              max: 1.0,
              onChanged: (v) => _apply(_layer.copyWith(opacity: v)),
            ),
          ],
        ),
      ),
    );

    entries.add(
      _StyleEntry(
        key: 'rotate',
        icon: Icons.rotate_right_rounded,
        label: 'Rotate',
        builder: () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${_layer.rotation.round()}°', style: WaUi.label),
            Slider(
              value: _layer.rotation.clamp(-180.0, 180.0),
              min: -180,
              max: 180,
              divisions: 72,
              onChanged: (v) => _apply(_layer.copyWith(rotation: v)),
            ),
          ],
        ),
      ),
    );

    entries.add(
      _StyleEntry(
        key: 'lock',
        icon: _layer.locked ? Icons.lock_rounded : Icons.lock_open_rounded,
        label: _layer.locked ? 'Locked' : 'Lock',
        directAction: () => _apply(_layer.copyWith(locked: !_layer.locked)),
      ),
    );

    entries.add(
      _StyleEntry(
        key: 'position',
        icon: Icons.open_with_rounded,
        label: 'Position',
        builder: () => Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _PercentField(
                    label: 'X',
                    value: _layer.x,
                    onChanged: (v) => _apply(_layer.copyWith(x: v)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PercentField(
                    label: 'Y',
                    value: _layer.y,
                    onChanged: (v) => _apply(_layer.copyWith(y: v)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _PercentField(
                    label: context.l10n.width,
                    value: _layer.width,
                    onChanged: (v) =>
                        _apply(_layer.copyWith(width: v.clamp(0.05, 1.0))),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PercentField(
                    label: context.l10n.height,
                    value: _layer.height,
                    onChanged: (v) =>
                        _apply(_layer.copyWith(height: v.clamp(0.03, 1.0))),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    // Lives inline in the editor's docked panel (CapCut-style: the canvas
    // stays visible above). Which option is active is driven by the
    // toolbar row above (it replaces itself with these same tabs), so
    // this only ever renders that one option's editor — no grid, no
    // internal navigation.
    final entries = _entries(context);
    final active = entries.firstWhere(
      (e) => e.key == widget.activeKey,
      orElse: () => entries.first,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [if (active.builder != null) active.builder!()],
    );
  }
}

class _StyleEntry {
  final String key;
  final IconData icon;
  final String label;
  final VoidCallback? directAction;
  final Widget Function()? builder;

  _StyleEntry({
    required this.key,
    required this.icon,
    required this.label,
    this.directAction,
    this.builder,
  });
}

class _GoLiveChip extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _GoLiveChip({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? Colors.black : Colors.black38,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Text(
          label,
          style: WaUi.body.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _DoneCheck extends StatelessWidget {
  final double size;
  final VoidCallback onTap;

  const _DoneCheck({required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.black,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, size: size * 0.6, color: Colors.white),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.black : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: WaUi.body.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : enabled
                ? Colors.black
                : const Color(0xFFBDBDBD),
          ),
        ),
      ),
    );
  }
}

class _CatalogPickerRow extends StatelessWidget {
  final String text;
  final bool filled;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _CatalogPickerRow({
    required this.text,
    required this.filled,
    required this.enabled,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: enabled ? Colors.white : const Color(0xFFF3F3F4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                enabled ? text : 'No catalog items yet',
                style: WaUi.body.copyWith(
                  fontSize: 15,
                  color: filled && enabled
                      ? Colors.black
                      : BarqodyChrome.secondaryText,
                ),
              ),
            ),
            if (filled && enabled)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close_rounded, size: 18),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: Colors.black45),
          ],
        ),
      ),
    );
  }
}

typedef _CatOpt = ({
  String id,
  String name,
  String type,
  String image,
  String price,
  String category,
});

class _CatalogPickerSheet extends StatefulWidget {
  final List<_CatOpt> options;
  final String selectedId;

  const _CatalogPickerSheet({required this.options, required this.selectedId});

  @override
  State<_CatalogPickerSheet> createState() => _CatalogPickerSheetState();
}

class _CatalogPickerSheetState extends State<_CatalogPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = widget.options
        .where(
          (o) =>
              q.isEmpty ||
              o.name.toLowerCase().contains(q) ||
              o.category.toLowerCase().contains(q),
        )
        .toList();
    final height = MediaQuery.of(context).size.height * 0.82;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: height,
        child: SheetHandleThen(
          child: Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Choose an item',
                          style: WaUi.toolsTitleOf(
                            size: 18,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      CircleCloseButton(onTap: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                if (widget.options.length > 6)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: WaUi.body.copyWith(fontSize: 15),
                      decoration: WaUi.fieldDecoration(
                        hintText: 'Search items',
                      ),
                    ),
                  ),
                Expanded(
                  child: list.isEmpty
                      ? Center(
                          child: Text(
                            'No items found',
                            style: WaUi.body.copyWith(
                              color: BarqodyChrome.secondaryText,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final o = list[i];
                            final selected = o.id == widget.selectedId;
                            final sub = [
                              if (o.category.trim().isNotEmpty) o.category,
                              o.price,
                            ].join('  ·  ');
                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => Navigator.pop(context, o),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.black
                                        : const Color(0xFFEAEAEA),
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(
                                        width: 60,
                                        height: 60,
                                        child: o.image.trim().isEmpty
                                            ? Container(
                                                color: const Color(0xFFF3F3F4),
                                                alignment: Alignment.center,
                                                child: const Icon(
                                                  Icons.image_outlined,
                                                  color: Colors.black38,
                                                ),
                                              )
                                            : CachedAppImage(
                                                url: o.image,
                                                width: 60,
                                                height: 60,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            o.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: WaUi.body.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            sub,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: WaUi.body.copyWith(
                                              fontSize: 13,
                                              color:
                                                  BarqodyChrome.secondaryText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Colors.black,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
