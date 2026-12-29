import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/models/lead.dart';
import 'package:tapni_app/providers/leads_provider.dart';
import 'package:tapni_app/providers/theme_provider.dart';
import 'package:tapni_app/screens/find_user_screen.dart';
import 'package:tapni_app/screens/scan_screen.dart';
import 'package:tapni_app/screens/scanned_profile_screen.dart';
import 'package:tapni_app/screens/contacts_search_screen.dart';
import 'package:tapni_app/utils/theme.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/custom_button.dart';
import 'package:tapni_app/widgets/filter_contacts_sheet.dart';
import 'package:tapni_app/widgets/wa_chats_widgets.dart';

import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';
import 'package:tapni_app/utils/app_motion.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/screens/chat/chat_privacy_screen.dart';
import 'package:tapni_app/screens/chat/messages_inbox_panel.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  int _sectionIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Always load on open — constructor fetch can race before auth token
      // is ready, which leaves an empty list until pull-to-refresh.
      final provider = context.read<LeadsProvider>();
      provider.fetchCategories();
      provider.fetchLeads();
      context.read<ChatProvider>().fetchThreads(silent: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _refreshContacts() {
    final provider = context.read<LeadsProvider>();
    return Future.wait([
      provider.fetchLeads(silent: true),
      provider.fetchCategories(),
    ]);
  }

  void _dismissKeyboard() {
    _searchFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _openScan() async {
    _dismissKeyboard();
    await Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => ScanScreen()));
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _dismissKeyboard();
    });
  }

  void _openFindUser() {
    _dismissKeyboard();
    Navigator.of(
      context,
    ).push(AppPageRoute(builder: (_) => FindUserScreen()));
  }

  void _showAddContactOptions(
    BuildContext context,
    LeadsProvider provider,
  ) {
    _dismissKeyboard();
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => _AddContactOptionsDialog(
        onAddForm: () {
          Navigator.of(ctx).pop();
          _showAddLeadSheet(context, provider);
        },
        onFindUser: () {
          Navigator.of(ctx).pop();
          _openFindUser();
        },
        onScanQr: () {
          Navigator.of(ctx).pop();
          _openScan();
        },
      ),
    );
  }

  Widget _contactsMessagesSegment(BuildContext context) {
    final unread = context.watch<ChatProvider>().totalUnread;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: WaUi.searchBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: _segmentChip(
                label: context.l10n.contacts,
                selected: _sectionIndex == 0,
                onTap: () => setState(() => _sectionIndex = 0),
              ),
            ),
            Expanded(
              child: _segmentChip(
                label: 'Messages',
                selected: _sectionIndex == 1,
                badge: unread > 0 ? unread : null,
                onTap: () => setState(() => _sectionIndex = 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    int? badge,
  }) {
    return Material(
      color: selected ? WaUi.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: WaUi.body.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              if (badge != null && badge > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: WaUi.buttonDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    style: WaUi.label.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leadsProvider = Provider.of<LeadsProvider>(context);
    final leadsList = leadsProvider.leads;
    final hasAnyContacts = leadsProvider.allLeads.isNotEmpty;
    final isFiltering = leadsProvider.activeCategoryId != null;

    return Scaffold(
      backgroundColor: WaUi.toolsScaffold,
      body: GestureDetector(
        onTap: _dismissKeyboard,
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WaChatsHeader(
                title: context.l10n.contacts,
                leading: widget.showBackButton
                    ? CircleBackButton(
                        onTap: () => Navigator.of(context).pop(),
                      )
                    : null,
                actions: [
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      size: 24,
                      color: Colors.black,
                    ),
                    color: WaUi.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(WaUi.radiusMd),
                    ),
                    onSelected: (value) {
                      if (value == 'privacy') {
                        Navigator.of(context).push(
                          AppPageRoute(
                            builder: (_) => const ChatPrivacyScreen(),
                          ),
                        );
                        return;
                      }
                      _onMenuAction(context, value, leadsProvider);
                    },
                    itemBuilder: (_) => [
                      if (_sectionIndex == 1)
                        PopupMenuItem(
                          value: 'privacy',
                          child: Text('Who can message you', style: WaUi.body),
                        ),
                      if (_sectionIndex == 0) ...[
                      PopupMenuItem(
                        value: 'filter',
                        child: Text(
                          context.l10n.filterContacts,
                          style: WaUi.body,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'categories',
                        child: Text(
                          context.l10n.manageCategories,
                          style: WaUi.body,
                        ),
                      ),
                      ],
                    ],
                  ),
                ],
              ),
              _contactsMessagesSegment(context),
              if (_sectionIndex == 1) const MessagesInboxPanel(),
              if (_sectionIndex == 0)
              WaChatSearchBar(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          hintText: 'Search contact',
                          readOnly: true,
                          onTap: () {
                            _dismissKeyboard();
                            Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) =>
                                    const ContactsSearchScreen(),
                              ),
                            );
                          },
                          trailing: Material(
                            color: Colors.black,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _showAddContactOptions(
                                context,
                                leadsProvider,
                              ),
                              child: const SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
              if (_sectionIndex == 0 &&
                  !leadsProvider.isLoading &&
                  hasAnyContacts)
              WaContactFilterChips(
                            key: ValueKey(
                              leadsProvider.categories
                                  .map((c) => c.id)
                                  .join(','),
                            ),
                            categories: List.of(leadsProvider.categories),
                            activeCategoryId:
                                leadsProvider.activeCategoryId,
                            onAllTap: () =>
                                leadsProvider.setActiveCategory(null),
                            onCategoryTap: (id) =>
                                leadsProvider.setActiveCategory(id),
                            onAddCategory: () => _showAddCategoryDialog(
                              context,
                              leadsProvider,
                            ),
                          ),
              if (_sectionIndex == 0)
              Expanded(
                child: RefreshIndicator(
                  color: Colors.black,
                  onRefresh: _refreshContacts,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      if (leadsProvider.isLoading && !hasAnyContacts)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppContentSwitcher(
                            child: KeyedSubtree(
                              key: ValueKey('contacts-shimmer'),
                              child: ContactsListShimmer(),
                            ),
                          ),
                        )
                      else if (leadsList.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: AppContentSwitcher(
                            child: KeyedSubtree(
                              key: ValueKey('contacts-empty'),
                              child: WaContactEmptyState(
                                isSearching: isFiltering,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.only(bottom: 120),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              return AppAppear(
                                index: index,
                                child: _buildContactRow(
                                  context,
                                  leadsList[index],
                                  leadsProvider,
                                ),
                              );
                            }, childCount: leadsList.length),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }

  void _onMenuAction(
    BuildContext context,
    String value,
    LeadsProvider provider,
  ) {
    switch (value) {
      case 'filter':
        showAppModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => FilterContactsSheet(),
        );
        break;
      case 'categories':
        _showCategoriesSheet(context, provider);
        break;
    }
  }

  void _showCategoriesSheet(BuildContext context, LeadsProvider provider) {
    showAppModalBottomSheet(
      context: context,
      backgroundColor: WaUi.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(WaUi.radiusLg),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SheetHeader(
                title: ctx.l10n.categories,
                onBack: () => Navigator.pop(ctx),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _categoryChip(
                      context: ctx,
                      provider: provider,
                      label: ctx.l10n.all,
                      selected: provider.activeCategoryId == null,
                      color: WaUi.secondaryText,
                      onTap: () {
                        provider.setActiveCategory(null);
                        Navigator.pop(ctx);
                      },
                    ),
                    ...provider.categories.map(
                      (category) => _categoryChip(
                        context: ctx,
                        provider: provider,
                        label: category.name,
                        selected: provider.activeCategoryId == category.id,
                        color: _parseColor(category.color),
                        onTap: () {
                          provider.setActiveCategory(category.id);
                          Navigator.pop(ctx);
                        },
                        onLongPress: () {
                          Navigator.pop(ctx);
                          showAppDialog(
                            context: context,
                            builder: (dialogCtx) => AlertDialog(
                              title: Text(
                                context.l10n.deleteCategory,
                                style: WaUi.title,
                              ),
                              content: Text(
                                context.l10n.deleteCategoryNamed(category.name),
                                style: WaUi.body,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogCtx),
                                  child: Text(
                                    context.l10n.cancel,
                                    style: WaUi.bodyMedium,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(dialogCtx);
                                    provider.deleteCategory(category.id);
                                  },
                                  child: Text(
                                    context.l10n.delete,
                                    style: WaUi.bodyMedium.copyWith(
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    ActionChip(
                      label: const Icon(Icons.add, size: 18),
                      backgroundColor: WaUi.navPill,
                      onPressed: () {
                        Navigator.pop(ctx);
                        _showAddCategoryDialog(context, provider);
                      },
                    ),
                  ],
                ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _categoryChip({
    required BuildContext context,
    required LeadsProvider provider,
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: FilterChip(
        label: Text(label, style: WaUi.body),
        selected: selected,
        showCheckmark: false,
        backgroundColor: WaUi.navPill,
        selectedColor: WaUi.buttonDark,
        labelStyle: WaUi.body.copyWith(
          color: selected ? Colors.white : WaUi.primaryText,
        ),
        side: BorderSide(color: color.withValues(alpha: 0.45)),
        onSelected: (_) => onTap(),
      ),
    );
  }

  // ── Add Lead Bottom Sheet ──────────────────────────────────────────────────
  void _showAddLeadSheet(BuildContext context, LeadsProvider provider) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final companyController = TextEditingController();
    final jobTitleController = TextEditingController();
    final websiteController = TextEditingController();
    final noteController = TextEditingController();
    final addressController = TextEditingController();

    showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Provider.of<ThemeProvider>(
          context,
          listen: false,
        ).isDarkMode;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.cardDarkBg : Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: isDark
                    ? AppTheme.greyBorderDark
                    : AppTheme.greyBorderLight,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SheetHeader(
                      title: ctx.l10n.captureNewContact,
                      padHorizontal: false,
                      onBack: () => Navigator.pop(ctx),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ctx.l10n.enterNetworkingContactDetailsBelow,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SizedBox(height: 24),

                    _buildFieldLabel(ctx.l10n.fullName),
                    TextFormField(
                      controller: nameController,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.person_outline),
                        hintText: ctx.l10n.janeDoe,
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? ctx.l10n.nameIsRequired
                          : null,
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(ctx.l10n.emailAddress),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.email_outlined),
                        hintText: ctx.l10n.janeCompanyCom,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return context.l10n.emailIsRequired;
                        if (!v.contains('@'))
                          return context.l10n.enterAValidEmail;
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.phoneNumber),
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '+1 (555) 123-4567',
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? context.l10n.phoneIsRequired
                          : null,
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.company),
                    TextFormField(
                      controller: companyController,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.business_outlined),
                        hintText: context.l10n.companyInc,
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.jobTitle),
                    TextFormField(
                      controller: jobTitleController,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.work_outline),
                        hintText: context.l10n.softwareEngineer,
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.website),
                    TextFormField(
                      controller: websiteController,
                      keyboardType: TextInputType.url,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.language_outlined),
                        hintText: context.l10n.httpsExampleHint,
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.address),
                    TextFormField(
                      controller: addressController,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined),
                        hintText: context.l10n.n123MainStCity,
                      ),
                    ),
                    SizedBox(height: 16),

                    _buildFieldLabel(context.l10n.note),
                    TextFormField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: WaUi.fieldDecoration(
                        prefixIcon: Icon(Icons.note_alt_outlined),
                        hintText: context.l10n.addANote,
                      ).copyWith(alignLabelWithHint: true),
                    ),
                    SizedBox(height: 28),

                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: context.l10n.saveContact,
                            onTap: () {
                              if (formKey.currentState!.validate()) {
                                provider.addLead(
                                  name: nameController.text.trim(),
                                  email: emailController.text.trim(),
                                  phone: phoneController.text.trim(),
                                  company: companyController.text.trim(),
                                  jobTitle: jobTitleController.text.trim(),
                                  website: websiteController.text.trim(),
                                  note: noteController.text.trim(),
                                  address: addressController.text.trim(),
                                );
                                Navigator.of(ctx).pop();
                                showAppToast(
                                      context,
                                      context.l10n.contactAddedSuccessfully,
                                      kind: AppToastKind.success,
                                    );
                              }
                            },
                            isGold: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Manage Contact Sheet (readonly → edit → save) ────────────────────────
  void _showManageContactSheet(
    BuildContext context,
    Lead lead,
    LeadsProvider provider,
  ) {
    final nameController = TextEditingController(text: lead.name);
    final emailController = TextEditingController(text: lead.email);
    final phoneController = TextEditingController(text: lead.phone);
    final companyController = TextEditingController(text: lead.company);
    final jobTitleController = TextEditingController(text: lead.jobTitle);
    final websiteController = TextEditingController(text: lead.website);
    final addressController = TextEditingController(text: lead.address);
    final noteController = TextEditingController(text: lead.note);
    bool isEditing = false;
    bool isSaving = false;
    showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Provider.of<ThemeProvider>(
          context,
          listen: false,
        ).isDarkMode;
        // Local state inside sheet

        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.cardDarkBg : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(
                    color: isDark
                        ? AppTheme.greyBorderDark
                        : AppTheme.greyBorderLight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SheetHeader(
                        title: ctx.l10n.manageContact,
                        padHorizontal: false,
                        onBack: () => Navigator.pop(ctx),
                        trailing: !isEditing
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white10
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.lock_outline,
                                      size: 12,
                                      color: isDark
                                          ? Colors.white38
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      ctx.l10n.readOnly2,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? Colors.white38
                                            : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
                      ),

                      // Categories chips
                      if (lead.category != null) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _parseColor(
                                  lead.category!.color,
                                ).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _parseColor(
                                    lead.category!.color,
                                  ).withOpacity(0.4),
                                ),
                              ),
                              child: Text(
                                lead.category!.name,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _parseColor(lead.category!.color),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      SizedBox(height: 20),

                      // ── Fields ──
                      _buildManageField(
                        label: ctx.l10n.fullName,
                        controller: nameController,
                        icon: Icons.person_outline,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.email,
                        controller: emailController,
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.phone,
                        controller: phoneController,
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.company,
                        controller: companyController,
                        icon: Icons.business_outlined,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.jobTitle,
                        controller: jobTitleController,
                        icon: Icons.work_outline,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.website,
                        controller: websiteController,
                        icon: Icons.language_outlined,
                        keyboardType: TextInputType.url,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.address,
                        controller: addressController,
                        icon: Icons.location_on_outlined,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),
                      SizedBox(height: 14),
                      _buildManageField(
                        label: ctx.l10n.note,
                        controller: noteController,
                        icon: Icons.note_alt_outlined,
                        maxLines: 3,
                        isEditing: isEditing,
                        isDark: isDark,
                      ),

                      const SizedBox(height: 28),

                      // ── Bottom Buttons ──
                      if (!isEditing)
                        // Edit button
                        Row(
                          children: [
                            // Close
                            GestureDetector(
                              onTap: () => Navigator.of(ctx).pop(),
                              child: Container(
                                width: WaUi.primaryButtonHeight,
                                height: WaUi.primaryButtonHeight,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white12
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Edit
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setSheetState(() => isEditing = true);
                                },
                                child: Container(
                                  height: WaUi.primaryButtonHeight,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(
                                      WaUi.primaryButtonHeight / 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.edit_outlined,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          context.l10n.edit,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        // Save + Cancel buttons
                        Row(
                          children: [
                            // Cancel edit
                            GestureDetector(
                              onTap: () {
                                // Reset controllers to original values
                                nameController.text = lead.name;
                                emailController.text = lead.email;
                                phoneController.text = lead.phone;
                                companyController.text = lead.company;
                                jobTitleController.text = lead.jobTitle;
                                websiteController.text = lead.website;
                                addressController.text = lead.address;
                                noteController.text = lead.note;
                                setSheetState(() => isEditing = false);
                              },
                              child: Container(
                                width: WaUi.primaryButtonHeight,
                                height: WaUi.primaryButtonHeight,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white12
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            // Save
                            Expanded(
                              child: GestureDetector(
                                onTap: isSaving
                                    ? null
                                    : () async {
                                        if (nameController.text
                                            .trim()
                                            .isEmpty) {
                                          showAppToast(
                                            context,
                                            context.l10n.nameIsRequired,
                                            kind: AppToastKind.warning,
                                          );
                                          return;
                                        }
                                        setSheetState(() => isSaving = true);
                                        final navCtx = ctx;
                                        final scaffoldCtx = context;
                                        final success = await provider
                                            .updateLead(lead.id, {
                                              'name': nameController.text
                                                  .trim(),
                                              'email': emailController.text
                                                  .trim(),
                                              'phone': phoneController.text
                                                  .trim(),
                                              'company': companyController.text
                                                  .trim(),
                                              'jobTitle': jobTitleController
                                                  .text
                                                  .trim(),
                                              'website': websiteController.text
                                                  .trim(),
                                              'address': addressController.text
                                                  .trim(),
                                              'note': noteController.text
                                                  .trim(),
                                            });
                                        setSheetState(() => isSaving = false);
                                        if (success) {
                                          if (navCtx.mounted) {
                                            Navigator.of(navCtx).pop();
                                          }
                                          if (scaffoldCtx.mounted) {
                                            showAppToast(
                                              scaffoldCtx,
                                              scaffoldCtx
                                                  .l10n
                                                  .contactUpdatedSuccessfully,
                                              kind: AppToastKind.success,
                                            );
                                          }
                                        } else {
                                          if (scaffoldCtx.mounted) {
                                            showAppToast(
                                              scaffoldCtx,
                                              scaffoldCtx
                                                  .l10n
                                                  .failedToUpdateContact,
                                              kind: AppToastKind.error,
                                            );
                                          }
                                        }
                                      },
                                child: Container(
                                  height: WaUi.primaryButtonHeight,
                                  decoration: BoxDecoration(
                                    color: isSaving
                                        ? Colors.black54
                                        : Colors.black,
                                    borderRadius: BorderRadius.circular(
                                      WaUi.primaryButtonHeight / 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: isSaving
                                        ? SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.check_rounded,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                context.l10n.save,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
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
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Manage Contact Field Helper ─────────────────────────────────────────────
  Widget _buildManageField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isEditing,
    required bool isDark,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white38 : Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: !isEditing,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          decoration: WaUi.fieldDecoration(
            prefixIcon: Icon(
              icon,
              size: 18,
              color: isEditing
                  ? (isDark ? Colors.white54 : Colors.black54)
                  : (isDark ? Colors.white24 : Colors.grey.shade400),
            ),
            hintText: isEditing ? context.l10n.enterField(label) : '',
            radius: 12,
          ),
        ),
      ],
    );
  }

  Future<bool> _confirmDeleteLead(BuildContext context, Lead lead) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteContact),
        content: Text(context.l10n.removeFromContacts(lead.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              context.l10n.delete,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  void _showAssignCategoryDialog(
    BuildContext context,
    Lead lead,
    LeadsProvider provider,
  ) {
    showAppDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(ctx.l10n.assignCategory),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: provider.categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ListTile(
                    title: Text(ctx.l10n.none),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await provider.updateLead(lead.id, {'category': ''});
                    },
                  );
                }
                final cat = provider.categories[index - 1];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _parseColor(cat.color),
                    radius: 12,
                  ),
                  title: Text(cat.name),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await provider.updateLead(lead.id, {'category': cat.id});
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showAddCategoryDialog(BuildContext context, LeadsProvider provider) {
    final nameCtrl = TextEditingController();
    String selectedColor = '#FF0000'; // Default red

    final colors = [
      '#FF0000',
      '#00FF00',
      '#0000FF',
      '#FFFF00',
      '#FF00FF',
      '#00FFFF',
      '#FFA500',
      '#800080',
    ];

    showAppDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(ctx.l10n.newCategory),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: WaUi.fieldDecoration(
                      labelText: ctx.l10n.categoryName,
                    ),
                  ),
                  SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: colors.map((colorStr) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = colorStr;
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: _parseColor(colorStr),
                          radius: 16,
                          child: selectedColor == colorStr
                              ? Icon(Icons.check, color: Colors.white, size: 16)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(context.l10n.cancel),
                ),
                TextButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isNotEmpty) {
                      Navigator.pop(ctx);
                      await provider.createCategory(
                        nameCtrl.text.trim(),
                        selectedColor,
                      );
                    }
                  },
                  child: Text(context.l10n.create),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _parseColor(String colorStr) {
    try {
      return Color(int.parse(colorStr.replaceAll('#', '0xff')));
    } catch (e) {
      return Colors.blue;
    }
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4.0, bottom: 6.0),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  String _contactPreview(Lead lead) {
    final username = lead.displayUsername;
    if (username.isNotEmpty) {
      return username.startsWith('@') ? username : '@$username';
    }
    if (lead.displayPhone.trim().isNotEmpty) return lead.displayPhone.trim();
    if (lead.note.trim().isNotEmpty) return lead.note.trim();
    final company = lead.displayCompany.trim();
    final job = lead.displayJobTitle.trim();
    if (job.isNotEmpty && company.isNotEmpty) return '$job · $company';
    if (company.isNotEmpty) return company;
    if (lead.displayEmail.trim().isNotEmpty) return lead.displayEmail.trim();
    return lead.isScannedContact
        ? context.l10n.scannedViaQR
        : context.l10n.noDetailsYet;
  }

  Widget? _previewIcon(Lead lead) {
    if (lead.isScannedContact) {
      return const Icon(Icons.done_all, size: 16, color: WaUi.readCheck);
    }
    return null;
  }

  Widget _buildContactRow(
    BuildContext context,
    Lead lead,
    LeadsProvider provider,
  ) {
    final displayName = lead.displayName;
    final photoUrl = lead.displayProfilePhoto;
    final l10n = context.l10n;

    return Dismissible(
      key: ValueKey('contact_${lead.id}'),
      direction: DismissDirection.horizontal,
      // Swipe right → assign (left action); swipe left → delete (right action).
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _showAssignCategoryDialog(context, lead, provider);
          return false;
        }
        return _confirmDeleteLead(context, lead);
      },
      onDismissed: (_) async {
        final success = await provider.deleteLead(lead.id);
        if (!mounted) return;
        showAppToast(
              context,
              success
                          ? l10n.contactRemoved(lead.name)
                          : l10n.somethingWentWrong,
              kind: success ? AppToastKind.success : AppToastKind.error,
            );
      },
      background: _swipeActionBackground(
        alignment: Alignment.centerLeft,
        color: WaUi.buttonDark,
        icon: Icons.label_outline,
        label: l10n.assignCategory,
      ),
      secondaryBackground: _swipeActionBackground(
        alignment: Alignment.centerRight,
        color: Colors.red,
        icon: Icons.delete_outline,
        label: l10n.deleteContact,
      ),
      child: WaChatListTile(
        name: displayName,
        preview: _contactPreview(lead),
        date: '',
        imageUrl: photoUrl,
        initial: displayName,
        avatarColor: waAvatarColorFor(displayName),
        categoryColor: null,
        highlightDate: false,
        previewIcon: null,
        verified: lead.isVerifiedContact,
        showDivider: true,
        onTap: () {
          if (lead.contactUser != null) {
            Navigator.of(context).push(
              AppPageRoute(
                builder: (_) => ScannedProfileScreen(user: lead.contactUser),
              ),
            );
          } else {
            _showManageContactSheet(context, lead, provider);
          }
        },
      ),
    );
  }

  Widget _swipeActionBackground({
    required Alignment alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alignment == Alignment.centerLeft
            ? [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ]
            : [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, color: Colors.white),
              ],
      ),
    );
  }
}

class _AddContactOptionsDialog extends StatelessWidget {
  const _AddContactOptionsDialog({
    required this.onAddForm,
    required this.onFindUser,
    required this.onScanQr,
  });

  final VoidCallback onAddForm;
  final VoidCallback onFindUser;
  final VoidCallback onScanQr;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BarqodyChrome.modalRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.addContact,
                    style: WaUi.toolsTitleOf(
                      size: 20,
                      weight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
                CircleCloseButton(onTap: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how you want to add a contact.',
              style: WaUi.body.copyWith(
                fontSize: 14,
                color: BarqodyChrome.bodyText,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _AddContactOptionBox(
                    label: 'Add Form',
                    asset: 'assets/images/png/person-icon.png',
                    fallbackIcon: Icons.person_add_alt_1_rounded,
                    onTap: onAddForm,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AddContactOptionBox(
                    label: context.l10n.findUser2,
                    asset: 'assets/images/png/search-icon.png',
                    fallbackIcon: Icons.person_search_rounded,
                    onTap: onFindUser,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AddContactOptionBox(
                    label: context.l10n.scanQR,
                    asset: 'assets/images/png/qr-code-icon.png',
                    fallbackIcon: Icons.qr_code_scanner_rounded,
                    onTap: onScanQr,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddContactOptionBox extends StatelessWidget {
  const _AddContactOptionBox({
    required this.label,
    required this.asset,
    required this.fallbackIcon,
    required this.onTap,
  });

  final String label;
  final String asset;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5F5F7),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 18, 10, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8E8ED)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Image.asset(
                    asset,
                    width: 24,
                    height: 24,
                    color: Colors.black,
                    errorBuilder: (_, __, ___) => Icon(
                      fallbackIcon,
                      size: 24,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: WaUi.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
