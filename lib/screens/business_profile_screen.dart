import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/screens/attendance/business/map_location_picker_screen.dart';
import 'package:tapni_app/utils/business_categories.dart';
import 'package:tapni_app/utils/business_features.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/radio_option_picker_sheet.dart';
import 'package:tapni_app/widgets/wa_primary_button.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/biz_ui.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _areaController;

  String? _industry;
  String _type = '';
  double? _latitude;
  double? _longitude;
  bool _saving = false;
  bool _resolvingAddress = false;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(context, listen: false).profile;
    _nameController = TextEditingController(text: profile.businessName ?? '');
    _addressController =
        TextEditingController(text: profile.businessAddress ?? '');
    _cityController = TextEditingController(text: profile.city ?? '');
    _areaController = TextEditingController(text: profile.area ?? '');
    _industry = profile.businessCategory;
    _type = resolvePersistedBusinessType(
      businessType: profile.businessType,
      businessCategory: profile.businessCategory,
    );
    _latitude = profile.latitude;
    _longitude = profile.longitude;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _pickIndustry() async {
    final selected = await showRadioOptionPickerSheet(
      context: context,
      selectedId: _industry,
      searchHint: context.l10n.businessCategory,
      options: kBusinessCategories
          .map(
            (c) => RadioPickerOption(
              id: c,
              label: businessCategoryLabel(context, c),
            ),
          )
          .toList(),
    );
    if (selected == null || selected == _industry || !mounted) return;
    setState(() => _industry = selected);
    final suggested = inferBusinessTypeFromCategory(selected);
    if (selected == 'Other' || suggested.isEmpty || suggested == _type) return;
    final change = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Switch to ${businessTypeLabel(suggested)} tools?'),
        content: Text(
          'Your tools are set up for ${businessTypeLabel(_type)}. '
          'Switching changes what you see in Business. '
          'Your current website and its items are not deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Keep ${businessTypeLabel(_type)}'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Switch'),
          ),
        ],
      ),
    );
    if (change == true && mounted) setState(() => _type = suggested);
  }

  Future<void> _pickType() async {
    final selected = await showRadioOptionPickerSheet(
      context: context,
      selectedId: _type,
      searchHint: 'Business type',
      options: kBusinessTypes
          .map((t) => RadioPickerOption(id: t, label: businessTypeLabel(t)))
          .toList(),
    );
    if (selected != null && mounted) setState(() => _type = selected);
  }

  Future<void> _pickLocation() async {
    final result = await MapLocationPickerScreen.open(
      context,
      initialLatitude: _latitude,
      initialLongitude: _longitude,
      radiusMeters: 80,
    );
    if (result == null || !mounted) return;

    setState(() {
      _latitude = result.latitude;
      _longitude = result.longitude;
      _resolvingAddress = true;
    });

    final geo = await _reverseGeocode(result.latitude, result.longitude);
    if (!mounted) return;
    setState(() {
      _resolvingAddress = false;
      if (geo != null) {
        if ((_addressController.text).trim().isEmpty &&
            (geo['address'] ?? '').isNotEmpty) {
          _addressController.text = geo['address']!;
        }
        if ((_cityController.text).trim().isEmpty &&
            (geo['city'] ?? '').isNotEmpty) {
          _cityController.text = geo['city']!;
        }
        if ((_areaController.text).trim().isEmpty &&
            (geo['area'] ?? '').isNotEmpty) {
          _areaController.text = geo['area']!;
        }
      }
    });
  }

  Future<Map<String, String>?> _reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=jsonv2&lat=$lat&lon=$lng&addressdetails=1',
      );
      final res = await http.get(
        uri,
        headers: {'User-Agent': 'BarqodyApp/1.0'},
      );
      if (res.statusCode != 200) return null;
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final address = (json['address'] as Map?)?.cast<String, dynamic>() ?? {};
      final display = (json['display_name']?.toString() ?? '').trim();
      final city = (address['city'] ??
              address['town'] ??
              address['village'] ??
              address['state_district'] ??
              '')
          .toString();
      final area = (address['suburb'] ??
              address['neighbourhood'] ??
              address['county'] ??
              '')
          .toString();
      return {
        'address': display,
        'city': city,
        'area': area,
      };
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _toast('Business name is required');
      return;
    }
    if ((_industry ?? '').trim().isEmpty) {
      _toast('Industry category is required');
      return;
    }
    if (_latitude == null || _longitude == null) {
      _toast('Please set your business location on the map');
      return;
    }

    setState(() => _saving = true);
    final response = await Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).updateBusinessProfile(
      businessName: name,
      businessCategory: _industry!.trim(),
      latitude: _latitude,
      longitude: _longitude,
      businessAddress: _addressController.text.trim(),
      city: _cityController.text.trim(),
      area: _areaController.text.trim(),
      businessType: _type,
      context: context,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (response.success) {
      Navigator.pop(context, true);
      return;
    }
    _toast(response.message ?? 'Could not save business profile');
  }

  void _toast(String message) {
    showAppToast(
          context,
          message,
          kind: AppToastKind.info,
        );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: WaUi.fieldDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BizUi.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            const ColoredBox(
              color: Colors.white,
              child: BarqodyTitleBar(title: 'Business details'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Text(
                    'Customers see this about your business. Your personal '
                    'card is edited separately in My Card.',
                    style: BizUi.sub(13.5),
                  ),
                  const BizSectionTitle('Name'),
                  _field(_nameController, context.l10n.businessName),
                  const BizSectionTitle('What you do'),
                  BizGroup(
                    children: [
                      BizRow(
                        icon: Icons.category_outlined,
                        title: context.l10n.businessCategory,
                        subtitle: _industry == null
                            ? 'Choose a category'
                            : businessCategoryLabel(context, _industry!),
                        onTap: _pickIndustry,
                      ),
                      BizRow(
                        icon: Icons.tune_rounded,
                        title: 'Business type',
                        subtitle:
                            '${businessTypeLabel(_type)} \u00b7 decides your tools',
                        onTap: _pickType,
                      ),
                    ],
                  ),
                  const BizSectionTitle('Location'),
                  BizGroup(
                    children: [
                      BizRow(
                        icon: Icons.place_outlined,
                        title: 'Pin on map',
                        subtitle: _resolvingAddress
                            ? 'Finding the address\u2026'
                            : _latitude == null
                                ? 'Not set yet'
                                : 'Location set. Tap to change.',
                        onTap: _resolvingAddress ? null : _pickLocation,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _addressController,
                    context.l10n.address,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _field(_cityController, 'City')),
                      const SizedBox(width: 12),
                      Expanded(child: _field(_areaController, 'Area')),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: WaPrimaryButton(
                label: _saving ? 'Saving\u2026' : context.l10n.saveChanges,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
