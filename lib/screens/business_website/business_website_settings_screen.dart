import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/models/business_website/business_website_models.dart';
import 'package:tapni_app/models/link_template.dart';
import 'package:tapni_app/helper/image_helper.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/repository/business_website_repo.dart';
import 'package:tapni_app/screens/business_website/business_presence_ui.dart';
import 'package:tapni_app/screens/business_website/business_website_customize_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_hours_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_ordering_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_guide_sheet.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_screen.dart'
    show catalogTypeFromWebsiteType;
import 'package:tapni_app/screens/business_website/business_website_webview_screen.dart';
import 'package:tapni_app/screens/business_website/booking_schedule_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/catalog_helper.dart'
    show catalogTypesMatch, resolveCatalogInventoryLink;
import 'package:tapni_app/widgets/auth_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/menu_catalog_sheet.dart';
import 'package:tapni_app/widgets/biz_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/business_completeness_sheet.dart';

// ignore_for_file: deprecated_member_use

/// Typed website hub — Menu (catalog) + Settings.
class BusinessWebsiteSettingsScreen extends StatefulWidget {
  final BusinessWebsite? initialWebsite;
  final LinkTemplate? linkTemplate;
  final int initialTab;

  const BusinessWebsiteSettingsScreen({
    super.key,
    this.initialWebsite,
    this.linkTemplate,
    this.initialTab = 0,
  });

  @override
  State<BusinessWebsiteSettingsScreen> createState() =>
      _BusinessWebsiteSettingsScreenState();
}

class _BusinessWebsiteSettingsScreenState
    extends State<BusinessWebsiteSettingsScreen>
    with SingleTickerProviderStateMixin {
  final _repo = BusinessWebsiteRepo();

  late TabController _tabs;
  BusinessWebsite? _website;
  BusinessWebsiteCatalog? _catalog;

  bool _loading = true;
  bool _togglingStatus = false;
  String? _error;
  int _menuReloadToken = 0;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _website = widget.initialWebsite;
    _loadAll();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final type = widget.initialWebsite?.websiteType;
    final id = widget.initialWebsite?.id;
    final mineRes = await _repo.getMine(
      websiteType: type,
      websiteId: id,
    );
    if (!mounted) return;
    if (!mineRes.success) {
      setState(() {
        _loading = false;
        _error = mineRes.message ?? 'Could not load website';
      });
      return;
    }

    final website = _repo.parseWebsite(mineRes.data) ?? widget.initialWebsite;
    if (website == null) {
      setState(() {
        _loading = false;
        _error = 'No business website yet';
      });
      return;
    }

    final catalogRes = await _repo.getCatalog(websiteType: website.websiteType);
    if (!mounted) return;

    setState(() {
      _website = website;
      _catalog =
          catalogRes.success ? _repo.parseCatalog(catalogRes.data) : null;
      _loading = false;
      _menuReloadToken++;
    });
  }

  Future<void> _syncProfileLink(BusinessWebsite website) async {
    final provider = Provider.of<ProfileProvider>(context, listen: false);
    await provider.addBusinessWebsiteLink(
      template: widget.linkTemplate,
      publicUrl: website.resolvedPublicUrl,
      context: context,
      websiteType: website.websiteType,
      catalogType: website.catalogType,
      // Draft / unpublished must not appear on public profiles.
      isPublic: website.isPublished,
    );
  }

  String get _hubTitle {
    switch (_website?.websiteType) {
      case 'service':
        return _isCateringSite ? 'Your packages' : 'Your services';
      case 'products':
        return _isStaySite ? 'Your rooms' : 'Your products';
      case 'portfolio':
        return 'Your portfolio';
      case 'menu':
      default:
        return 'Your menu';
    }
  }

  String get _tabMenuLabel {
    switch (_website?.websiteType) {
      case 'service':
        return _isCateringSite ? 'Packages' : 'Services';
      case 'products':
        return _isStaySite ? 'Rooms' : 'Products';
      case 'portfolio':
        return 'Portfolio';
      case 'menu':
      default:
        return 'Menu';
    }
  }

  String get _catalogLabel {
    switch (_website?.websiteType) {
      case 'service':
        return _isCateringSite ? 'Packages' : 'Services';
      case 'products':
        return _isStaySite ? 'Rooms' : 'Products';
      case 'portfolio':
        return 'Portfolio';
      case 'menu':
      default:
        return widget.linkTemplate?.label.isNotEmpty == true
            ? widget.linkTemplate!.label
            : 'Menu';
    }
  }

  String get _typeNoun {
    switch (_website?.websiteType) {
      case 'service':
        return _isCateringSite ? 'packages' : 'services';
      case 'products':
        return _isStaySite ? 'rooms' : 'products';
      case 'portfolio':
        return 'portfolio';
      case 'menu':
      default:
        return 'menu';
    }
  }

  Future<void> _rebindCatalogAfterSave() async {
    final website = _website;
    if (website == null || !mounted) return;
    final provider = Provider.of<ProfileProvider>(context, listen: false);
    final catalogType = catalogTypeFromWebsiteType(website.websiteType);
    final linked = resolveCatalogInventoryLink(
      links: provider.profile.socialLinks,
      catalogType: catalogType,
      catalogLinkId: website.catalogLinkId,
    );
    // Bind only same-type inventory; clear stale cross-type ids (e.g. menu → portfolio).
    final nextId = linked?.id ?? '';
    if (nextId != website.catalogLinkId) {
      final res = await _repo.updateWebsite(
        {'catalogLinkId': nextId},
        websiteId: website.id,
        websiteType: website.websiteType,
      );
      if (!mounted) return;
      final updated = res.success ? _repo.parseWebsite(res.data) : null;
      if (updated != null) setState(() => _website = updated);
    }
    setState(() => _menuReloadToken++);
  }

  Future<void> _preview() async {
    final website = _website;
    if (website == null) return;

    if (website.isPublished) {
      await Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => BusinessWebsiteWebViewScreen(
            url: website.resolvedPublicUrl,
            title: 'Live Preview',
            previewMode: true,
          ),
        ),
      );
      return;
    }

    final res = await _repo.previewMine(
      websiteId: website.id,
      websiteType: website.websiteType,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
            context,
            res.message ?? 'Could not load preview',
            kind: AppToastKind.error,
          );
      return;
    }
    final preview = _repo.parsePreview(res.data);
    if (preview == null || preview.html.isEmpty) {
      showAppToast(
            context,
            'Preview was empty',
            kind: AppToastKind.warning,
          );
      return;
    }
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => BusinessWebsiteWebViewScreen(
          html: preview.html,
          title: 'Live Preview',
          previewMode: true,
        ),
      ),
    );
  }

  Future<void> _sharePublicLink() async {
    final website = _website;
    if (website == null) return;
    if (!website.isPublished) {
      final publish = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Publish to share'),
          content: const Text(
            'Turn Status on so anyone with the link can open it in a browser.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Publish & share'),
            ),
          ],
        ),
      );
      if (publish != true) return;
      await _setPublished(true);
      if (!mounted || _website?.isPublished != true) return;
    }
    final name = Provider.of<ProfileProvider>(context, listen: false)
            .profile
            .businessName
            ?.trim()
            .isNotEmpty ==
        true
        ? Provider.of<ProfileProvider>(context, listen: false)
            .profile
            .businessName!
        : Provider.of<ProfileProvider>(context, listen: false).profile.name;
    await Share.share(
      'Visit $name: ${_website!.resolvedPublicUrl}',
      subject: name,
    );
  }

  Future<void> _openInBrowser() async {
    final website = _website;
    if (website == null) return;
    if (!website.isPublished) {
      showAppToast(
            context,
            'Turn Status on so the public link works in any browser',
            kind: AppToastKind.info,
          );
      return;
    }
    final uri = Uri.tryParse(website.resolvedPublicUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  bool get _isMenuSite =>
      (_website?.websiteType ?? widget.initialWebsite?.websiteType ?? 'menu')
          .toLowerCase() ==
      'menu';

  /// Sites that take cart orders: menus and product shops (not stays).
  bool get _takesOrders {
    final type =
        (_website?.websiteType ?? widget.initialWebsite?.websiteType ?? 'menu')
            .toLowerCase();
    return type == 'menu' ||
        (type == 'products' &&
            Provider.of<ProfileProvider>(context, listen: false)
                    .profile
                    .businessType !=
                'stay');
  }

  bool get _isServiceSite {
    final t =
        (_website?.websiteType ?? widget.initialWebsite?.websiteType ?? '')
            .toLowerCase();
    return t == 'service' || t == 'services';
  }

  bool get _isCateringSite {
    if (!_isServiceSite) return false;
    final website = _website ?? widget.initialWebsite;
    final label = (widget.linkTemplate?.label ?? '').toLowerCase();
    if (label.contains('cater')) return true;
    return website != null && isCateringWebsite(website);
  }

  bool get _isStaySite =>
      _website?.websiteType == 'products' &&
      context.read<ProfileProvider>().profile.businessType == 'stay';

  Future<void> _openSchedule() async {
    final website = _website;
    if (website == null) return;
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => BookingScheduleScreen(website: website)),
    );
    if (mounted) setState(() => _menuReloadToken++);
  }

  int _activeMenuItemCount() {
    final website = _website;
    if (website == null || !mounted) return 0;
    final provider = Provider.of<ProfileProvider>(context, listen: false);
    final linked = resolveCatalogInventoryLink(
      links: provider.profile.socialLinks,
      catalogType: catalogTypeFromWebsiteType(website.websiteType),
      catalogLinkId: website.catalogLinkId,
    );
    final items = linked?.catalogItems ?? const [];
    return items
        .where((i) => i.isActive && i.name.trim().isNotEmpty)
        .length;
  }

  Future<void> _setPublished(bool published) async {
    if (_togglingStatus) return;
    if (published && _isMenuSite && _activeMenuItemCount() < 1) {
      showAppToast(
        context,
        'Add menu items before publishing your website.',
        kind: AppToastKind.warning,
      );
      return;
    }
    if (published && !await ensureBusinessProfileComplete(context)) return;
    if (!mounted) return;
    setState(() => _togglingStatus = true);
    final res = await _repo.updateWebsite(
      {'status': published ? 'published' : 'unpublished'},
      websiteId: _website?.id,
      websiteType: _website?.websiteType,
    );
    if (!mounted) return;
    setState(() => _togglingStatus = false);
    if (!res.success) {
      showAppToast(
            context,
            res.message ?? 'Could not update status',
            kind: AppToastKind.error,
          );
      return;
    }
    final website = _repo.parseWebsite(res.data);
    if (website != null) {
      setState(() => _website = website);
      await _syncProfileLink(website);
    }
    if (!mounted) return;
    showAppToast(
      context,
      published
          ? 'Your website is live. Share the link with customers.'
          : 'Your website is now hidden from customers.',
      kind: AppToastKind.success,
    );
  }

  static const _timezones = [
    'Asia/Karachi',
    'Asia/Kolkata',
    'Asia/Dhaka',
    'Asia/Dubai',
    'Asia/Riyadh',
    'Asia/Qatar',
    'Asia/Kuwait',
    'Asia/Bahrain',
    'Asia/Muscat',
    'Asia/Kabul',
    'Asia/Tehran',
    'Asia/Kuala_Lumpur',
    'Asia/Singapore',
    'Asia/Jakarta',
    'Asia/Shanghai',
    'Asia/Tokyo',
    'Australia/Sydney',
    'Europe/Istanbul',
    'Europe/London',
    'Europe/Paris',
    'Europe/Berlin',
    'Europe/Moscow',
    'Africa/Cairo',
    'Africa/Lagos',
    'Africa/Johannesburg',
    'America/New_York',
    'America/Chicago',
    'America/Los_Angeles',
    'America/Toronto',
    'America/Sao_Paulo',
  ];

  Future<void> _pickTimezone() async {
    final website = _website;
    if (website == null) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          children: [
            for (final zone in _timezones)
              ListTile(
                title: Text(zone.replaceAll('_', ' ')),
                trailing: zone == website.ordering.timezone
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(sheet, zone),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == website.ordering.timezone) return;
    final next = website.ordering.copyWith(timezone: picked);
    final res = await _repo.updateWebsite(
      {'ordering': next.toJson()},
      websiteId: website.id,
      websiteType: website.websiteType,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
        context,
        res.message ?? 'Could not save timezone',
        kind: AppToastKind.error,
      );
      return;
    }
    final updated = _repo.parseWebsite(res.data);
    setState(() {
      _website = updated ?? website.copyWith(ordering: next);
    });
  }

  Future<void> _setOrdersPaused(bool paused) async {
    final website = _website;
    if (website == null) return;
    final next = website.ordering.copyWith(ordersPaused: paused);
    final res = await _repo.updateWebsite(
      {'ordering': next.toJson()},
      websiteId: website.id,
      websiteType: website.websiteType,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
        context,
        res.message ?? 'Could not update pause',
        kind: AppToastKind.error,
      );
      return;
    }
    final updated = _repo.parseWebsite(res.data);
    setState(() {
      _website = updated ?? website.copyWith(ordering: next);
    });
  }

  Future<void> _openHours() async {
    final website = _website;
    if (website == null) return;
    final result = await Navigator.of(context).push<BusinessWebsite>(
      AppPageRoute(
        builder: (_) => BusinessWebsiteHoursScreen(website: website),
      ),
    );
    if (result != null && mounted) {
      setState(() => _website = result);
    }
  }

  Future<void> _openOrdering() async {
    final website = _website;
    if (website == null) return;
    final result = await Navigator.of(context).push<BusinessWebsite>(
      AppPageRoute(
        builder: (_) => BusinessWebsiteOrderingScreen(website: website),
      ),
    );
    if (result != null && mounted) {
      setState(() => _website = result);
    }
  }

  Future<void> _deleteWebsite() async {
    final website = _website;
    if (website == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $_tabMenuLabel?'),
        content: Text(
          'If you delete this, your $_typeNoun website, all items, categories, '
          'and template settings will be permanently removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete everything',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final res = await _repo.deleteWebsite(
      websiteId: website.id,
      websiteType: website.websiteType,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
            context,
            res.message ?? 'Could not delete website',
            kind: AppToastKind.error,
          );
      return;
    }

    final provider = Provider.of<ProfileProvider>(context, listen: false);
    final catalogType = catalogTypeFromWebsiteType(website.websiteType);
    // Remove website tile + any leftover catalog inventory of this type.
    final cleaned = provider.profile.socialLinks
        .where(
          (link) => !(
              (link.isBusinessWebsiteLink || link.isCatalogLink) &&
              catalogTypesMatch(link.catalogType, catalogType)),
        )
        .toList();
    if (cleaned.length != provider.profile.socialLinks.length) {
      await provider.updateLinks(links: cleaned, context: context);
    }
    if (!mounted) return;
    showAppToast(
          context,
          '$_tabMenuLabel deleted',
          kind: AppToastKind.success,
        );
    Navigator.of(context).pop();
  }

  String? _templateDefaultThemeColor(BusinessWebsite website) {
    final catalog = _catalog;
    if (catalog != null) {
      for (final t in catalog.templates) {
        if (t.id == website.templateId && t.defaultThemeColor.isNotEmpty) {
          return t.defaultThemeColor;
        }
      }
    }
    return website.design.themeColor;
  }

  Future<void> _openCustomize() async {
    final website = _website;
    if (website == null) return;
    final updated = await Navigator.of(context).push<BusinessWebsite>(
      AppPageRoute(
        builder: (_) => BusinessWebsiteCustomizeScreen(
          website: website,
          templateDefaultThemeColor: _templateDefaultThemeColor(website),
        ),
      ),
    );
    if (!mounted) return;
    if (updated != null) {
      setState(() => _website = updated);
    } else {
      // Reload in case preview-only session left no pop value but save happened.
      final res = await _repo.getMine(
        websiteType: website.websiteType,
        websiteId: website.id,
      );
      if (!mounted) return;
      final fresh = res.success ? _repo.parseWebsite(res.data) : null;
      if (fresh != null) setState(() => _website = fresh);
    }
  }

  Future<void> _changeTemplate() async {
    final catalog = _catalog;
    final website = _website;
    if (catalog == null || website == null) return;

    // Only templates for this site's subcategory (never other categories).
    var templates = catalog.templates
        .where((t) => t.templateType == website.websiteType)
        .toList();
    final subId = website.subcategoryId;
    if (subId != null && subId.isNotEmpty) {
      templates =
          templates.where((t) => t.subcategoryId == subId).toList();
    } else {
      final catId = website.categoryId;
      if (catId != null && catId.isNotEmpty) {
        templates =
            templates.where((t) => t.categoryId == catId).toList();
      }
    }
    if (templates.isEmpty) {
      showAppToast(
            context,
            'No templates for this business type',
            kind: AppToastKind.info,
          );
      return;
    }

    final selected = await Navigator.of(context).push<WebsiteTemplateSummary>(
      AppPageRoute(
        builder: (_) => _TemplateChooserScreen(
          templates: templates,
          currentTemplateId: website.templateId,
          typeLabel: _tabMenuLabel,
          onPreviewSample: _previewTemplateSample,
        ),
      ),
    );
    if (selected == null || selected.id == website.templateId) return;

    final res = await _repo.updateWebsite(
      {'templateId': selected.id},
      websiteId: website.id,
      websiteType: website.websiteType,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
            context,
            res.message ?? 'Could not switch template',
            kind: AppToastKind.error,
          );
      return;
    }
    final updated = _repo.parseWebsite(res.data);
    if (updated != null) setState(() => _website = updated);
  }

  Future<void> _previewTemplateSample(WebsiteTemplateSummary template) async {
    final res = await _repo.previewTemplateSample(
      templateId: template.id,
      asJson: true,
    );
    if (!mounted) return;
    if (!res.success) {
      showAppToast(
            context,
            res.message ?? 'Could not open sample',
            kind: AppToastKind.error,
          );
      return;
    }
    final preview = _repo.parsePreview(res.data);
    if (preview == null || preview.html.isEmpty) {
      showAppToast(
            context,
            'Sample preview was empty',
            kind: AppToastKind.warning,
          );
      return;
    }
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => BusinessWebsiteWebViewScreen(
          html: preview.html,
          title: '${template.name} sample',
          previewMode: true,
          sampleDemoPreview: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BwUi.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            BarqodyTitleBar(
              title: _hubTitle,
              onBack: () => Navigator.of(context).pop(),
            ),
            _buildTabs(),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.black),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AuthUi.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AuthPrimaryPillButton(
                                  label: 'Retry',
                                  onPressed: _loadAll,
                                ),
                              ],
                            ),
                          ),
                        )
                      : TabBarView(
                          controller: _tabs,
                          children: [
                            _buildMenuTab(),
                            _buildSettingsTab(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE8E8E8), width: 1),
        ),
      ),
      child: TabBar(
        controller: _tabs,
        labelColor: Colors.black,
        unselectedLabelColor: const Color(0xFF9CA3AF),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        indicatorColor: Colors.black,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: _tabMenuLabel),
          const Tab(text: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    final website = _website;
    if (website == null) return const SizedBox.shrink();
    final provider = Provider.of<ProfileProvider>(context, listen: false);
    final catalogType = catalogTypeFromWebsiteType(website.websiteType);
    final existing = resolveCatalogInventoryLink(
      links: provider.profile.socialLinks,
      catalogType: catalogType,
      catalogLinkId: website.catalogLinkId,
    );

    final sheet = MenuCatalogSheet(
      key: ValueKey('menu-tab-$_menuReloadToken-${existing?.id ?? 'new'}'),
      catalogLabel: _catalogLabel,
      catalogType: catalogType,
      provider: provider,
      existingLink: existing,
      template: widget.linkTemplate,
      embedded: true,
      onSaved: () {
        _rebindCatalogAfterSave();
      },
    );
    if (website.isPublished) return sheet;
    return Column(
      children: [
        _draftBanner(),
        Expanded(child: sheet),
      ],
    );
  }

  Widget _draftBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF6E5),
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Not live yet. Customers cannot see this website.',
              style: TextStyle(fontSize: 13, color: Color(0xFF7A4B00)),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.black),
            onPressed: _togglingStatus ? null : () => _setPublished(true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  Future<void> _openSetupGuide() {
    return showBusinessWebsiteSetupGuide(
      context,
      websiteType: _website?.websiteType ?? 'menu',
      openAudience: GuideAudience.business,
    );
  }

  Future<void> _changeProfileIcon() async {
    final website = _website;
    if (website == null) return;
    final provider = Provider.of<ProfileProvider>(context, listen: false);
    final catalogType = catalogTypeFromWebsiteType(website.websiteType);
    bool matches(SocialLink link) =>
        (link.isBusinessWebsiteLink || link.isCatalogLink) &&
        catalogTypesMatch(link.catalogType, catalogType);
    if (!provider.profile.socialLinks.any(matches)) {
      showAppToast(
        context,
        'Publish your website first, then change its icon.',
        kind: AppToastKind.info,
      );
      return;
    }

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_outlined, color: Colors.black),
              title: const Text('Choose my own image'),
              onTap: () => Navigator.pop(ctx, 'pick'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh_rounded, color: Colors.black),
              title: const Text('Use default icon'),
              onTap: () => Navigator.pop(ctx, 'reset'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    var logo = '';
    if (choice == 'pick') {
      final file = await pickFile();
      if (file == null || !file.hasData) return;
      logo = await pickedToBase64(file);
    }
    if (!mounted) return;
    await provider.updateLinks(
      links: [
        for (final link in provider.profile.socialLinks)
          matches(link) ? link.copyWith(logoUrl: logo) : link,
      ],
      context: context,
    );
    if (!mounted) return;
    showAppToast(context, 'Icon updated', kind: AppToastKind.success);
  }

  Widget _buildSettingsTab() {
    final w = _website!;
    final bookings = _isServiceSite || _isStaySite;
    final paused = w.ordering.ordersPaused;

    Widget pauseRow(String title) => BizRow(
          icon: Icons.pause_circle_outline_rounded,
          title: title,
          subtitle: paused
              ? 'Customers can browse but not order or book'
              : 'Currently accepting',
          trailing: Switch.adaptive(
            value: paused,
            activeTrackColor: Colors.black,
            onChanged: _setOrdersPaused,
          ),
        );

    Widget timezoneRow() => BizRow(
          icon: Icons.public_rounded,
          title: 'Time zone',
          subtitle: w.ordering.timezone.replaceAll('_', ' '),
          onTap: _pickTimezone,
        );

    return ColoredBox(
      color: BizUi.pageBg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _statusCard(w),
          const BizSectionTitle('Design'),
          BizGroup(
            children: [
              BizRow(
                icon: Icons.dashboard_customize_outlined,
                title: 'Template',
                subtitle: w.templateName ?? 'Choose a template',
                onTap: _changeTemplate,
              ),
              BizRow(
                icon: Icons.apps_rounded,
                title: 'Profile icon',
                subtitle: 'The icon customers tap on your profile',
                onTap: _changeProfileIcon,
              ),
              BizRow(
                icon: Icons.palette_outlined,
                title: 'Colours & headline',
                subtitle: 'Theme colour, headline and branding',
                onTap: _openCustomize,
              ),
            ],
          ),
          if (_takesOrders) ...[
            const BizSectionTitle('Orders'),
            BizGroup(
              children: [
                BizRow(
                  icon: Icons.schedule_rounded,
                  title: 'Opening hours',
                  subtitle: 'Days and times you take orders',
                  onTap: _openHours,
                ),
                BizRow(
                  icon: Icons.delivery_dining_outlined,
                  title: _isMenuSite ? 'Pickup & delivery' : 'Delivery settings',
                  subtitle: 'Fees, minimum order and areas',
                  onTap: _openOrdering,
                ),
                timezoneRow(),
                pauseRow('Pause orders'),
              ],
            ),
          ],
          if (bookings) ...[
            const BizSectionTitle('Bookings'),
            BizGroup(
              children: [
                if (_isServiceSite)
                  BizRow(
                    icon: Icons.schedule_rounded,
                    title: 'Booking schedule',
                    subtitle: 'Working days, hours and slot length',
                    onTap: _openSchedule,
                  ),
                timezoneRow(),
                pauseRow('Pause bookings'),
              ],
            ),
          ],
          const BizSectionTitle('More'),
          BizGroup(
            children: [
              BizRow(
                icon: Icons.help_outline_rounded,
                title: 'How your website works',
                subtitle: 'Go live, catalog, orders and rewards',
                onTap: _openSetupGuide,
              ),
              BizRow(
                icon: Icons.open_in_browser_rounded,
                title: 'Open in browser',
                subtitle: w.displayHostPath,
                onTap: _openInBrowser,
              ),
              BizRow(
                icon: Icons.delete_outline_rounded,
                title: 'Delete website',
                subtitle: 'Removes the website, its items and template',
                danger: true,
                onTap: _deleteWebsite,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard(BusinessWebsite w) {
    final live = w.isPublished;
    Widget action(IconData icon, String label, VoidCallback onTap) => Expanded(
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black,
              side: const BorderSide(color: BizUi.border),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BizUi.title(12.5),
                ),
              ],
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BizUi.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BizPill(
                label: live ? 'Live' : 'Draft',
                color: live ? BizUi.liveFg : BizUi.draftFg,
                background: live ? BizUi.liveBg : BizUi.draftBg,
              ),
              const Spacer(),
              if (_togglingStatus)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
              else
                Switch.adaptive(
                  value: live,
                  activeTrackColor: Colors.black,
                  onChanged: _setPublished,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            live
                ? 'Customers can see your website'
                : 'Only you can see it. Turn the switch on to publish.',
            style: BizUi.title(15),
          ),
          const SizedBox(height: 4),
          Text(w.displayHostPath, style: BizUi.sub()),
          const SizedBox(height: 14),
          Row(
            children: [
              action(Icons.visibility_outlined, 'Preview', _preview),
              const SizedBox(width: 8),
              action(Icons.ios_share_rounded, 'Share', _sharePublicLink),
              const SizedBox(width: 8),
              action(Icons.link_rounded, 'Copy', () async {
                await Clipboard.setData(
                  ClipboardData(text: w.resolvedPublicUrl),
                );
                if (!mounted) return;
                showAppToast(
                  context,
                  'Link copied',
                  kind: AppToastKind.success,
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full-screen template grid — same feel as first-time create “Choose style”.
class _TemplateChooserScreen extends StatefulWidget {
  final List<WebsiteTemplateSummary> templates;
  final String? currentTemplateId;
  final String typeLabel;
  final Future<void> Function(WebsiteTemplateSummary template) onPreviewSample;

  const _TemplateChooserScreen({
    required this.templates,
    required this.currentTemplateId,
    required this.typeLabel,
    required this.onPreviewSample,
  });

  @override
  State<_TemplateChooserScreen> createState() => _TemplateChooserScreenState();
}

class _TemplateChooserScreenState extends State<_TemplateChooserScreen> {
  WebsiteTemplateSummary? _selected;
  bool _blockSelect = false;
  late final List<WebsiteTemplateSummary> _orderedTemplates;

  @override
  void initState() {
    super.initState();
    _orderedTemplates = List<WebsiteTemplateSummary>.from(widget.templates);
    final currentId = widget.currentTemplateId;
    if (currentId != null && currentId.isNotEmpty) {
      for (final t in _orderedTemplates) {
        if (t.id == currentId) {
          _selected = t;
          break;
        }
      }
      // Selected template first when chooser opens.
      _orderedTemplates.sort((a, b) {
        final aSel = a.id == currentId;
        final bSel = b.id == currentId;
        if (aSel == bSel) return 0;
        return aSel ? -1 : 1;
      });
    }
  }

  Future<void> _openSample(WebsiteTemplateSummary template) async {
    _blockSelect = true;
    try {
      await widget.onPreviewSample(template);
    } finally {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (mounted) _blockSelect = false;
    }
  }

  void _selectTemplate(WebsiteTemplateSummary template) {
    if (_blockSelect) return;
    setState(() => _selected = template);
  }

  @override
  Widget build(BuildContext context) {
    return BwPresenceScaffold(
      title: 'Choose style',
      onBack: () => Navigator.of(context).pop(),
      bottom: BwBottomCta(
        label: 'Use Template',
        onPressed: _selected == null
            ? null
            : () => Navigator.of(context).pop(_selected),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            'Choose Style',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              height: 1.15,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick a ${widget.typeLabel.toLowerCase()} template.',
            style: const TextStyle(
              fontSize: 15,
              color: AuthUi.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _orderedTemplates.length,
            itemBuilder: (context, index) {
              final t = _orderedTemplates[index];
              final selected = _selected?.id == t.id;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == _orderedTemplates.length - 1 ? 0 : 14,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? Colors.black : BwUi.cardBorder,
                      // Same width always — thicker selected border gets clipped.
                      width: 2,
                    ),
                  ),
                  // Don't clip the border; round only the inner content.
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _selectTemplate(t),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ColoredBox(
                                    color: BwUi.iconTileBg,
                                    child: t.thumbnail.isNotEmpty
                                        ? Image.network(
                                            t.thumbnail,
                                            fit: BoxFit.cover,
                                            alignment: Alignment.center,
                                            errorBuilder: (_, __, ___) =>
                                                const Center(
                                              child: Icon(
                                                Icons.web_asset,
                                                color: Colors.black45,
                                              ),
                                            ),
                                          )
                                        : const Center(
                                            child: Icon(
                                              Icons.web_asset,
                                              color: Colors.black45,
                                            ),
                                          ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Material(
                                      color: Colors.white,
                                      elevation: 1.5,
                                      shadowColor: Colors.black26,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () => _openSample(t),
                                        child: const SizedBox(
                                          width: 36,
                                          height: 36,
                                          child: Icon(
                                            Icons.open_in_new_rounded,
                                            size: 18,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              color: selected ? Colors.black : Colors.white,
                              padding:
                                  const EdgeInsets.fromLTRB(14, 14, 14, 14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                  if (selected) ...[
                                    const SizedBox(width: 10),
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 22,
                                      color: Colors.white,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
