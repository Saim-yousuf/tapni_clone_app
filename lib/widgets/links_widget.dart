import 'dart:convert';

import 'package:tapni_app/screens/business/open_business_website.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/helper/image_helper.dart';
import 'package:tapni_app/helper/launcher.dart';
import 'package:tapni_app/helper/link_entries_cache.dart';
import 'package:tapni_app/models/link_template.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/country_dial_codes.dart';
import 'package:tapni_app/utils/phone_utils.dart';
import 'package:tapni_app/utils/release_features.dart';
import 'package:tapni_app/utils/theme.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/contact_card_sheet.dart' as contact_card;
import 'package:tapni_app/widgets/country_picker_sheet.dart';
import 'package:tapni_app/widgets/link_platform_icon.dart';
import 'package:tapni_app/widgets/menu_catalog_sheet.dart';
import 'package:tapni_app/widgets/business_completeness_sheet.dart';
import 'package:tapni_app/repository/business_website_repo.dart';
import 'package:tapni_app/screens/business_website/business_website_settings_screen.dart';
import 'package:tapni_app/screens/business_website/business_website_setup_screen.dart'
    show BusinessWebsiteSetupScreen, websiteTypeFromCatalogType;
import 'package:tapni_app/screens/catalog/document_link_form_screen.dart';
import 'package:tapni_app/screens/gallery_link_screen.dart';
import 'package:tapni_app/utils/app_motion.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/widgets/pro_upgrade_sheet.dart';
import 'package:tapni_app/utils/business_features.dart';
import 'package:tapni_app/utils/catalog_helper.dart';

import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';
import 'package:tapni_app/widgets/app_toast.dart';

class _LinkEntryDraft {
  _LinkEntryDraft({
    String? id,
    String name = '',
    String value = '',
    this.logo = '',
    this.isPublic = true,
    this.dialCountry,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       nameController = TextEditingController(text: name),
       valueController = TextEditingController(text: value);

  final String id;
  final TextEditingController nameController;
  final TextEditingController valueController;
  String logo;
  bool isPublic;
  /// Selected dial country for phone-type entries (login picker sheet).
  CountryDialCode? dialCountry;

  void dispose() {
    nameController.dispose();
    valueController.dispose();
  }

  LinkEntry toEntry({bool isPhone = false}) {
    var value = valueController.text.trim();
    if (isPhone && value.isNotEmpty) {
      final dial = dialCountry ?? defaultCountryDialCodeFallback;
      value = PhoneUtils.normalize(value, countryCode: dial.code);
    }
    return LinkEntry(
      id: id,
      name: nameController.text.trim(),
      value: value,
      logo: logo.isNotEmpty ? logo : null,
      isPublic: isPublic,
    );
  }
}

class LinkSheet {
  Future<void> showAddLinkBottomSheet(
    BuildContext context,
    ProfileProvider provider,
  ) async {
    if (provider.linkCatalog.isEmpty && !provider.isLinkCatalogLoading) {
      provider.fetchLinkCatalog();
    }

    // Close Add Links → child flow → reopen picker ONLY when child returns
    // via back (true). Save / navigate / delete ends the session.
    while (context.mounted) {
      final selected = await _presentAddLinkPicker(context, provider);
      if (!context.mounted || selected == null) return;
      // Sheet Future can resolve before reverse animation finishes — wait it out
      // so the next modal isn't pushed on a still-dismissing route.
      await Future<void>.delayed(AppMotion.sheetReverse);
      if (!context.mounted) return;
      final reopenPicker = await _openSelectedTemplate(
        context,
        selected,
        provider,
      );
      if (!context.mounted || !reopenPicker) return;
    }
  }

  Future<LinkTemplate?> _presentAddLinkPicker(
    BuildContext parentContext,
    ProfileProvider provider,
  ) {
    bool isSearching = false;
    return showAppModalBottomSheet<LinkTemplate>(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: BarqodyChrome.scaffold,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            final searchController = TextEditingController();

            return StatefulBuilder(
              builder: (context, setSheetState) {
                return Column(
                  children: [
                    const SizedBox(height: 10),
                    const SheetDragHandle(),
                    //Header Open
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            CircleBackButton(onTap: () => Navigator.pop(ctx)),
                            Expanded(
                              child: isSearching
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: TextField(
                                        controller: searchController,
                                        autofocus: true,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.black,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: ctx.l10n.searchLinks,
                                          hintStyle: const TextStyle(
                                            color: BarqodyChrome.secondaryText,
                                          ),
                                          filled: true,
                                          fillColor: BarqodyChrome.fieldFill,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        onChanged: (_) => setSheetState(() {}),
                                      ),
                                    )
                                  : Text(
                                      ctx.l10n.addLink,
                                      textAlign: TextAlign.center,
                                      style: WaUi.toolsTitleOf(
                                        size: 20,
                                        weight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    ),
                            ),
                            CircleAssetButton(
                              asset: 'assets/images/png/search-icon.png',
                              iconSize: 16,
                              child: isSearching
                                  ? Image.asset(
                                      CircleCloseButton.asset,
                                      width: 18,
                                      height: 18,
                                      color: Colors.black,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: Colors.black,
                                      ),
                                    )
                                  : null,
                              onTap: () {
                                setSheetState(() {
                                  isSearching = !isSearching;
                                  if (!isSearching) searchController.clear();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    //Header Close
                    Expanded(
                      child: Consumer<ProfileProvider>(
                        builder: (context, watchedProvider, _) {
                          if (watchedProvider.isLinkCatalogLoading &&
                              watchedProvider.linkCatalog.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Colors.black,
                                strokeWidth: 2.5,
                              ),
                            );
                          }

                          if (watchedProvider.linkCatalog.isNotEmpty) {
                            final query = searchController.text
                                .trim()
                                .toLowerCase();
                            final countryFiltered = filterCatalogByUserCountry(
                              watchedProvider.linkCatalog,
                              _userCountry(watchedProvider),
                            );
                            final hasGallery = watchedProvider.profile.socialLinks
                                .any((link) => link.isGalleryLink);
                            final hasBusinessWebsite = watchedProvider
                                .profile.socialLinks
                                .any((link) => link.isBusinessWebsiteLink);
                            var dedupedCatalog = countryFiltered;
                            if (hasGallery) {
                              dedupedCatalog = dedupedCatalog
                                  .map(
                                    (category) => category.copyWith(
                                      templates: category.templates
                                          .where(
                                            (template) =>
                                                !isGalleryLinkTemplate(
                                                  template,
                                                ),
                                          )
                                          .toList(),
                                    ),
                                  )
                                  .where(
                                    (category) =>
                                        category.templates.isNotEmpty,
                                  )
                                  .toList();
                            }
                            if (hasBusinessWebsite) {
                              dedupedCatalog = dedupedCatalog
                                  .map(
                                    (category) => category.copyWith(
                                      templates: category.templates
                                          .where(
                                            (template) =>
                                                !isBusinessWebsiteLinkTemplate(
                                                  template,
                                                ),
                                          )
                                          .toList(),
                                    ),
                                  )
                                  .where(
                                    (category) =>
                                        category.templates.isNotEmpty,
                                  )
                                  .toList();
                            }
                            if (!ReleaseFeatures.canManageCatalogOrWebsiteLinks) {
                              dedupedCatalog = dedupedCatalog
                                  .map(
                                    (category) => category.copyWith(
                                      templates: category.templates
                                          .where(
                                            (template) =>
                                                template.actionType !=
                                                    'menu_catalog' &&
                                                template.actionType !=
                                                    'business_website' &&
                                                !isBusinessWebsiteLinkTemplate(
                                                  template,
                                                ),
                                          )
                                          .toList(),
                                    ),
                                  )
                                  .where(
                                    (category) =>
                                        category.templates.isNotEmpty,
                                  )
                                  .toList();
                            } else {
                              // Menu-first rollout: hide disabled website/catalog types.
                              dedupedCatalog = dedupedCatalog
                                  .map(
                                    (category) => category.copyWith(
                                      templates: category.templates
                                          .where((template) {
                                            final action =
                                                template.actionType;
                                            if (action != 'menu_catalog' &&
                                                action !=
                                                    'business_website' &&
                                                !isBusinessWebsiteLinkTemplate(
                                                  template,
                                                )) {
                                              return true;
                                            }
                                            final type =
                                                (template.catalogType ??
                                                        'menu')
                                                    .trim();
                                            return ReleaseFeatures
                                                .isCatalogOrWebsiteTypeEnabled(
                                              type.isEmpty ? 'menu' : type,
                                            );
                                          }).toList(),
                                    ),
                                  )
                                  .where(
                                    (category) =>
                                        category.templates.isNotEmpty,
                                  )
                                  .toList();
                            }
                            final catalog = query.isEmpty
                                ? dedupedCatalog
                                : dedupedCatalog
                                      .map((category) {
                                        final templates = category.templates
                                            .where(
                                              (template) =>
                                                  template.label
                                                      .toLowerCase()
                                                      .contains(query) ||
                                                  category.name
                                                      .toLowerCase()
                                                      .contains(query),
                                            )
                                            .toList();
                                        return LinkCategory(
                                          id: category.id,
                                          name: category.name,
                                          templates: templates,
                                        );
                                      })
                                      .where(
                                        (category) =>
                                            category.templates.isNotEmpty,
                                      )
                                      .toList();

                            return SingleChildScrollView(
                              controller: scrollController,
                              // Horizontal inset lives on category titles +
                              // each row's scroll padding so cards aren't
                              // clipped mid-card at the padded edges.
                              padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...catalog
                                    .map(
                                      (category) => _buildTemplateCategory(
                                        parentContext,
                                        ctx,
                                        category,
                                        provider,
                                      ),
                                    )
                                    .toList(),
                                ],
                              ),
                            );
                          }

                          return Center(
                            child: Text(
                              context.l10n.noLinkTemplatesAvailable,
                              style: WaUi.body.copyWith(
                                fontSize: 16,
                                color: BarqodyChrome.secondaryText,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  /// Returns `true` only when the user pressed back on a child sheet
  /// (reopen Add Links). Save / delete / push-navigation → `false`.
  Future<bool> _openSelectedTemplate(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider,
  ) async {
    final isProUser = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).isProUser;

    if (template.isPro && !isProUser) {
      await showAppModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const ProUpgradeSheet(),
      );
      // Still browsing templates after dismissing Pro sheet.
      return true;
    }
    if (isDocumentsLinkTemplate(template) ||
        template.actionType == 'document') {
      await Navigator.push(
        context,
        AppPageRoute(
          builder: (_) => DocumentLinkFormScreen(
            provider: provider,
            template: template,
          ),
        ),
      );
      return false;
    } else if (isGalleryLinkTemplate(template) ||
        template.actionType == 'gallery') {
      if (provider.profile.socialLinks.any((link) => link.isGalleryLink)) {
        showAppToast(
              context,
              context.l10n.profileTabGallery,
              kind: AppToastKind.info,
            );
        return false;
      }
      await provider.addGalleryLink(template: template, context: context);
      if (context.mounted) {
        await Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => GalleryLinkScreen(
              items: provider.profile.gallery,
              isOwner: true,
            ),
          ),
        );
      }
      return false;
    } else if (isBusinessWebsiteLinkTemplate(template) ||
        template.actionType == 'business_website') {
      if (!ReleaseFeatures.canManageCatalogOrWebsiteLinks) return false;
      showAppToast(
            context,
            'Use Menu, Services, Products, or Portfolio instead',
            kind: AppToastKind.info,
          );
      return false;
    } else if (template.actionType == 'menu_catalog') {
      if (!ReleaseFeatures.canManageCatalogOrWebsiteLinks) return false;
      await _openTypedWebsiteFromCatalogTemplate(context, template, provider);
      return false;
    } else if (template.actionType == 'contact_card') {
      final existing = _findExistingLinkForTemplate(provider, template);
      if (existing != null) {
        return showExistingLinkBottomSheet(context, existing, provider);
      }
      return contact_card.showContactCardBottomSheet(
        context,
        template,
        provider,
      );
    } else if (_isCustomTemplate(template)) {
      return _showCustomTemplateBottomSheet(context, template, provider);
    } else if (template.fieldType == 'bank') {
      final existing = _findExistingLinkForTemplate(provider, template);
      if (existing != null) {
        return showExistingLinkBottomSheet(context, existing, provider);
      }
      return _showBankTemplateBottomSheet(context, template, provider);
    } else {
      final existing = _findExistingLinkForTemplate(provider, template);
      if (existing != null) {
        return showExistingLinkBottomSheet(context, existing, provider);
      }
      return _showNewTemplateLinkBottomSheet(context, template, provider);
    }
  }

  void _openMenuCatalogFromTemplate(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider, {
    SocialLink? existingLink,
  }) async {
    final ok = await ensureBusinessProfileComplete(context);
    if (!ok || !context.mounted) return;

    final catalogType = _resolveCatalogType(existingLink, template, provider);
    final catalogLabel = existingLink != null &&
            existingLink.platformName.isNotEmpty
        ? existingLink.platformName
        : template.label;
    final resolvedTemplate =
        _catalogTemplateMatchesType(template, catalogType)
            ? template
            : (_findCatalogTemplateByType(catalogType, provider) ?? template);

    if (catalogType != 'documents') {
      await openBusinessWebsite(
        context,
        websiteType: websiteTypeFromCatalogType(catalogType),
        template: template,
      );
      return;
    }

    await showMenuCatalogSheet(
      context: context,
      catalogLabel: catalogLabel,
      catalogType: catalogType,
      provider: provider,
      existingLink: existingLink,
      template: resolvedTemplate,
    );
  }

  LinkTemplate? _findLinkTemplate(SocialLink link, ProfileProvider provider) {
    LinkTemplate? byId;
    if (link.templateId != null && link.templateId!.isNotEmpty) {
      for (final category in provider.linkCatalog) {
        for (final template in category.templates) {
          if (template.id == link.templateId) {
            byId = template;
            break;
          }
        }
        if (byId != null) break;
      }
    }

    final linkType = link.catalogType?.trim();
    if (linkType == null || linkType.isEmpty) return byId;

    LinkTemplate? byType;
    for (final category in provider.linkCatalog) {
      for (final template in category.templates) {
        if (linkType == 'documents' && isDocumentsLinkTemplate(template)) {
          return template;
        }
        if (template.actionType == 'menu_catalog' &&
            template.catalogType == linkType) {
          byType = template;
          break;
        }
      }
      if (byType != null) break;
    }

    return byType ?? byId;
  }

  LinkTemplate? _findCatalogTemplateByType(
    String catalogType,
    ProfileProvider provider,
  ) {
    for (final category in provider.linkCatalog) {
      for (final template in category.templates) {
        if (template.actionType == 'menu_catalog' &&
            template.catalogType == catalogType) {
          return template;
        }
      }
    }
    return null;
  }

  bool _catalogTemplateMatchesType(LinkTemplate template, String catalogType) {
    if (template.actionType != 'menu_catalog') return false;
    final type = template.catalogType?.trim();
    if (type == null || type.isEmpty) return catalogType == 'catalog';
    return type == catalogType;
  }

  String _resolveCatalogType(
    SocialLink? link,
    LinkTemplate? template,
    ProfileProvider provider,
  ) {
    final fromLink = link?.catalogType?.trim();
    if (fromLink != null && fromLink.isNotEmpty) return fromLink;

    final fromTemplate = template?.catalogType?.trim();
    if (fromTemplate != null && fromTemplate.isNotEmpty) return fromTemplate;

    return CatalogHelper.typeForCategory(provider.profile.businessCategory);
  }

  Future<void> _openCatalogLinkEditor(
    BuildContext context,
    SocialLink link,
    ProfileProvider provider, {
    LinkTemplate? template,
  }) async {
    final ok = await ensureBusinessProfileComplete(context);
    if (!ok || !context.mounted) return;

    final catalogType = _resolveCatalogType(link, template, provider);
    final catalogLabel = link.platformName.isNotEmpty
        ? link.platformName
        : (template?.label ??
            CatalogHelper.labelForCategory(
              provider.profile.businessCategory,
              context.l10n,
            ));
    final resolvedTemplate = template != null &&
            _catalogTemplateMatchesType(template, catalogType)
        ? template
        : _findCatalogTemplateByType(catalogType, provider);

    if (catalogType != 'documents') {
      await openBusinessWebsite(
        context,
        websiteType: websiteTypeFromCatalogType(catalogType),
        template: template,
      );
      return;
    }

    await showMenuCatalogSheet(
      context: context,
      catalogLabel: catalogLabel,
      catalogType: catalogType,
      provider: provider,
      existingLink: link,
      template: resolvedTemplate,
    );
  }

  Widget _buildTemplateCategory(
    BuildContext context,
    BuildContext sheetContext,
    LinkCategory category,
    ProfileProvider provider,
  ) {
    final templates = category.templates;
    const gap = 12.0;
    const labelSlot = 28.0;
    // Fit 3 full tiles between side pads so edges aren't mid-card clipped;
    // remaining tiles stay reachable by scrolling to the true end.
    final screenW = MediaQuery.sizeOf(context).width;
    final tile = ((screenW - BarqodyChrome.sidePad * 2 - gap * 2) / 3)
        .clamp(100.0, LinkPlatformIcon.catalogTileSize);
    final radius = LinkPlatformIcon.cornerRadius(tile);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BarqodyChrome.sidePad,
            ),
            child: Text(
              category.name,
              style: WaUi.toolsTitleOf(
                size: 16,
                weight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: tile + 6 + labelSlot,
            width: double.infinity,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              primary: false,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: BarqodyChrome.sidePad,
              ),
              itemCount: templates.length,
              separatorBuilder: (_, __) => const SizedBox(width: gap),
              itemBuilder: (context, index) {
                final template = templates[index];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(radius),
                    onTap: () {
                      if (Navigator.of(sheetContext).canPop()) {
                        Navigator.of(sheetContext).pop(template);
                      }
                    },
                    child: SizedBox(
                      width: tile,
                      child: Column(
                        children: [
                          _buildTemplateLogo(
                            template.logo,
                            size: tile,
                            radius: radius,
                            isPro: template.isPro,
                            context: context,
                            template: template,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            template.label,
                            style: WaUi.body.copyWith(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String? _userCountry(ProfileProvider provider) {
    final fromProfile = provider.profile.country?.trim();
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    return regionKeyFromPhone(
      provider.profile.phone,
      regionOptions: Constants.countries,
    );
  }

  bool _isCustomTemplate(LinkTemplate template) {
    final label = template.label.toLowerCase();
    return template.isSystem &&
        (label.contains('custom link') || label.contains('custom bank'));
  }

  /// Find an already-added link for this catalog template (e.g. WhatsApp).
  /// Custom links are excluded so users can add multiple custom URLs.
  SocialLink? _findExistingLinkForTemplate(
    ProfileProvider provider,
    LinkTemplate template,
  ) {
    if (_isCustomTemplate(template)) return null;
    if (template.actionType == 'menu_catalog' ||
        template.actionType == 'gallery' ||
        template.actionType == 'document' ||
        template.actionType == 'business_website' ||
        isGalleryLinkTemplate(template) ||
        isDocumentsLinkTemplate(template) ||
        isBusinessWebsiteLinkTemplate(template)) {
      return null;
    }

    final links = provider.profile.socialLinks;
    final templateId = template.id.trim();
    if (templateId.isNotEmpty) {
      for (final link in links) {
        if (link.templateId == templateId) return link;
      }
    }

    final label = template.label.trim().toLowerCase();
    if (label.isEmpty) return null;

    for (final link in links) {
      if (link.isGalleryLink ||
          link.isDocumentLink ||
          link.isCatalogLink ||
          link.isBusinessWebsiteLink) {
        continue;
      }
      final linkLabel = link.platformName.trim().toLowerCase();
      if (linkLabel == label) return link;
      if (label.contains('whatsapp') &&
          (link.platform == SocialPlatform.whatsApp ||
              linkLabel.contains('whatsapp'))) {
        return link;
      }
    }
    return null;
  }

  Future<String> _pickLogoBase64() async {
    final file = await pickFile();
    if (file == null || !file.hasData) return '';
    return pickedToBase64(file);
  }

  Future<bool> _showCustomTemplateBottomSheet(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider, {
    SocialLink? existingLink,
  }) async {
    if (template.fieldType == 'bank') {
      return _showBankTemplateBottomSheet(
        context,
        template,
        provider,
        allowCustomMeta: true,
        existingLink: existingLink,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelController = TextEditingController(
      text: existingLink?.platformName ?? '',
    );
    final drafts = _draftsFromLink(existingLink);
    String logo = existingLink?.logoUrl ?? '';
    bool showLink = existingLink?.isPublic ?? true;

    final result = await showAppModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.9,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF111111) : Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.only(top: 14, bottom: 14),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SheetHeader(
                        title: ctx.l10n.customLink,
                        onBack: () => Navigator.pop(ctx, true),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final pickedLogo = await _pickLogoBase64();
                                    if (pickedLogo.isNotEmpty) {
                                      setState(() => logo = pickedLogo);
                                    }
                                  },
                                  child: _selectedLogoTile(logo),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _sheetTextField(
                                    labelController,
                                    context.l10n.label,
                                    TextInputType.text,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _buildMultiEntryEditors(
                              context: context,
                              drafts: drafts,
                              valueHint: context.l10n.link,
                              keyboardType: TextInputType.url,
                              onChanged: () => setState(() {}),
                            ),
                            const SizedBox(height: 14),
                            _showPublicToggle(
                              context: context,
                              isDark: isDark,
                              value: showLink,
                              onChanged: (value) =>
                                  setState(() => showLink = value),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                if (existingLink != null) ...[
                                  _deleteCircleButton(() async {
                                    await provider.deleteSocialLink(
                                      existingLink.id,
                                      context,
                                    );
                                    Navigator.pop(ctx, false);
                                  }),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: _saveButton(
                                    context: context,
                                    onPressed: () async {
                                      final label =
                                          labelController.text.trim();
                                      final entries =
                                          _entriesFromDrafts(drafts);
                                      if (label.isEmpty || entries.isEmpty) {
                                        return;
                                      }
                                      if (existingLink == null) {
                                        await provider.addCustomTemplateLink(
                                          template: template,
                                          label: label,
                                          value: entries.first.value,
                                          showLink: showLink,
                                          context: context,
                                          logo: logo,
                                          entries: entries,
                                        );
                                      } else {
                                        await provider
                                            .updateCustomTemplateLink(
                                          link: existingLink,
                                          label: label,
                                          value: entries.first.value,
                                          showLink: showLink,
                                          context: context,
                                          logo: logo,
                                          entries: entries,
                                        );
                                      }
                                      Navigator.pop(ctx, false);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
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
    return result == true;
  }

  Widget _selectedLogoTile(String logo) {
    Widget image;
    if (logo.isNotEmpty) {
      if (logo.startsWith('http://') || logo.startsWith('https://')) {
        image = ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CachedNetworkImage(
            imageUrl: logo,
            width: 60,
            height: 60,
            fit: BoxFit.contain,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
            useOldImageOnUrlChange: true,
            errorWidget: (_, __, ___) => _logoPlaceholder(true),
            placeholder: (_, __) => const ColoredBox(color: Color(0xFFF5F5F5)),
          ),
        );
      } else {
        try {
          image = ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.memory(
              base64Decode(logo),
              width: 60,
              height: 60,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _logoPlaceholder(true),
            ),
          );
        } catch (_) {
          image = _logoPlaceholder(true);
        }
      }
    } else {
      image = _logoPlaceholder(false);
    }

    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          image,
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(
                Icons.edit_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoPlaceholder(bool selected) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: selected ? Colors.black : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        selected ? Icons.check_rounded : Icons.add_photo_alternate,
        color: selected ? Colors.white : Colors.black54,
      ),
    );
  }

  Widget _deleteCircleButton(VoidCallback onPressed) {
    return Material(
      color: const Color(0xFFFF3B30),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Image.asset(
              'assets/images/png/trash-bin-icon.png',
              width: 20,
              height: 20,
              color: Colors.white,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.delete_outline,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _showBankTemplateBottomSheet(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider, {
    bool allowCustomMeta = false,
    SocialLink? existingLink,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bankDetails = existingLink?.bankDetails ?? {};
    final labelController = TextEditingController(
      text:
          existingLink?.platformName ?? (allowCustomMeta ? '' : template.label),
    );
    final holderController = TextEditingController(
      text: bankDetails['accountHolderName'] ?? '',
    );
    final ibanController = TextEditingController(
      text: bankDetails['iban'] ?? '',
    );
    final accountController = TextEditingController(
      text: bankDetails['accountNumber'] ?? '',
    );
    String logo = existingLink?.logoUrl ?? '';
    bool showLink = existingLink?.isPublic ?? true;

    final result = await showAppModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF111111) : Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SheetHeader(
                      title: allowCustomMeta
                          ? context.l10n.customBank
                          : template.label,
                      padHorizontal: false,
                      onBack: () => Navigator.pop(ctx, true),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: allowCustomMeta
                              ? () async {
                                  final pickedLogo = await _pickLogoBase64();
                                  if (pickedLogo.isNotEmpty) {
                                    setState(() => logo = pickedLogo);
                                  }
                                }
                              : null,
                          child: allowCustomMeta
                              ? _selectedLogoTile(
                                  logo.isNotEmpty ? logo : template.logo,
                                )
                              : _buildTemplateLogo(
                                  logo.isNotEmpty ? logo : template.logo,
                                  size: 60,
                                  isPro: template.isPro,
                                  context: context,
                                ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: _sheetTextField(
                            labelController,
                            context.l10n.label,
                            TextInputType.text,
                            readOnly: !allowCustomMeta,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    _sheetTextField(
                      holderController,
                      context.l10n.accountHolderName,
                      TextInputType.name,
                    ),
                    SizedBox(height: 12),
                    _sheetTextField(
                      ibanController,
                      context.l10n.ibanNumber,
                      TextInputType.text,
                    ),
                    SizedBox(height: 12),
                    _sheetTextField(
                      accountController,
                      context.l10n.accountNumber,
                      TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    _showPublicToggle(
                      context: context,
                      isDark: isDark,
                      value: showLink,
                      onChanged: (value) => setState(() => showLink = value),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        if (existingLink != null) ...[
                          _deleteCircleButton(() async {
                            await provider.deleteSocialLink(
                              existingLink.id,
                              context,
                            );
                            Navigator.pop(ctx, false);
                          }),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: _saveButton(
                            context: context,
                            onPressed: () async {
                              final label = labelController.text.trim();
                              final holder = holderController.text.trim();
                              final iban = ibanController.text.trim();
                              final account = accountController.text.trim();
                              if (label.isEmpty ||
                                  holder.isEmpty ||
                                  (iban.isEmpty && account.isEmpty)) {
                                return;
                              }
                              final details = {
                                'accountHolderName': holder,
                                'iban': iban,
                                'accountNumber': account,
                              };
                              if (existingLink == null) {
                                await provider.addCustomTemplateLink(
                                  template: template,
                                  label: label,
                                  value: iban.isNotEmpty ? iban : account,
                                  showLink: showLink,
                                  context: context,
                                  logo: logo,
                                  bankDetails: details,
                                );
                              } else {
                                await provider.updateCustomTemplateLink(
                                  link: existingLink,
                                  label: label,
                                  value: iban.isNotEmpty ? iban : account,
                                  showLink: showLink,
                                  context: context,
                                  logo: logo,
                                  bankDetails: details,
                                );
                              }
                              Navigator.pop(ctx, false);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    return result == true;
  }

  /// Barqody-style light-grey rounded field (fill `#F2F2F7`, no border).
  InputDecoration _barqodyFieldDecoration({
    String? hintText,
    Widget? prefixIcon,
    Widget? prefix,
    EdgeInsetsGeometry? contentPadding,
    double radius = 14,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide.none,
    );
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontSize: 15,
        color: BarqodyChrome.secondaryText,
      ),
      filled: true,
      fillColor: BarqodyChrome.fieldFill,
      prefixIcon: prefixIcon,
      prefix: prefix,
      contentPadding:
          contentPadding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border,
      disabledBorder: border,
    );
  }

  Widget _sheetTextField(
    TextEditingController controller,
    String hint,
    TextInputType keyboardType, {
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      decoration: _barqodyFieldDecoration(hintText: hint),
    );
  }

  Widget _showPublicToggle({
    required BuildContext context,
    required bool isDark,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: BarqodyChrome.fieldFill,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            context.l10n.showLink,
            style: WaUi.body.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          Switch(
            value: value,
            activeColor: Colors.white,
            activeTrackColor: Colors.black,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  /// Light grey circle + black plus (Create New Link reference).
  Widget _addEntryCircleButton(VoidCallback onPressed) {
    return Material(
      color: BarqodyChrome.circleBtn,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Image.asset(
              'assets/images/png/plus-icon.png',
              width: 14,
              height: 14,
              color: Colors.black,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.add, size: 18, color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }

  Widget _saveButton({
    required BuildContext context,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: WaUi.primaryButtonHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlack,
          shape: const StadiumBorder(),
          elevation: 0,
        ),
        child: Text(
          context.l10n.save,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateLogo(
    String logo, {
    double size = 60,
    double radius = 14,
    required bool isPro,
    required BuildContext context,
    LinkTemplate? template,
  }) {
    if (template != null &&
        (template.actionType == 'menu_catalog' ||
            isBusinessWebsiteLinkTemplate(template)) &&
        !isDocumentsLinkTemplate(template)) {
      return BusinessLinkIcon(
        catalogType: template.catalogType,
        label: template.label,
        size: size,
      );
    }
    final isProUser = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).isProUser;
    final innerRadius = (radius - 1).clamp(0.0, radius);
    final isDocuments = template?.catalogType == 'documents' ||
        template?.label.trim().toLowerCase() == 'documents';
    final isGallery =
        template != null && isGalleryLinkTemplate(template);
    final isCustom = template != null && _isCustomTemplate(template);
    final isContactCard = template?.actionType == 'contact_card' ||
        (template?.label.toLowerCase().contains('contact') ?? false);
    final fit = isCustom ? BoxFit.contain : BoxFit.cover;
    final logoPadding = isCustom ? size * 0.1 : 0.0;

    Widget logoImage({required Widget errorWidget}) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(innerRadius),
          child: logo.isEmpty
              ? errorWidget
              : Padding(
                  padding: EdgeInsets.all(logoPadding),
                  child: CachedNetworkImage(
                    imageUrl: logo.replaceAll(" ", ""),
                    width: size,
                    height: size,
                    fit: fit,
                    alignment: Alignment.center,
                    fadeInDuration: Duration.zero,
                    fadeOutDuration: Duration.zero,
                    useOldImageOnUrlChange: true,
                    errorWidget: (_, __, ___) => errorWidget,
                    placeholder: (_, __) =>
                        const ColoredBox(color: Color(0xFFF5F5F5)),
                  ),
                ),
        ),
      );
    }

    final placeholder = isGallery
        ? ColoredBox(
            color: const Color(0xFFF1F5F9),
            child: Center(
              child: Icon(
                Icons.photo_library_rounded,
                color: const Color(0xFF0F172A),
                size: size * 0.42,
              ),
            ),
          )
        : isDocuments
        ? ColoredBox(
            color: const Color(0xFF1B4F72),
            child: Center(
              child: Icon(
                Icons.description_outlined,
                color: Colors.white,
                size: size * 0.42,
              ),
            ),
          )
        : isContactCard
            ? Image.asset(
                SocialLink.getAssetPath(SocialPlatform.contact),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => ColoredBox(
                  color: Colors.grey.shade200,
                  child: Center(
                    child: Icon(Icons.person, size: size * 0.42),
                  ),
                ),
              )
        : isCustom &&
                (template?.label.toLowerCase().contains('bank') ?? false)
            ? ColoredBox(
                color: Colors.white,
                child: Center(
                  child: Icon(
                    Icons.account_balance_rounded,
                    color: Colors.black87,
                    size: size * 0.42,
                  ),
                ),
              )
            : ColoredBox(
                color: Colors.grey.shade200,
                child: Center(child: Icon(Icons.link)),
              );

    final image = logoImage(errorWidget: placeholder);

    if (isPro && !isProUser) {
      return Stack(
        alignment: Alignment.topRight,
        clipBehavior: Clip.none,
        children: [
          image,
          CircleAvatar(
            radius: 15,
            backgroundColor: Colors.black,
            child: Image.asset(
              "assets/images/png/premium-icon2.png",
              width: 20,
              height: 20,
              fit: BoxFit.cover,
            ),
          ),
        ],
      );
    }

    return image;
  }

  CountryDialCode _defaultDialCountry(BuildContext context) {
    try {
      final profile =
          Provider.of<ProfileProvider>(context, listen: false).profile;
      final fromIso = findCountryByIso(isoCodeFromUserCountry(profile.country));
      if (fromIso != null) return fromIso;
      final fromPhone = findCountryByPhone(profile.phone);
      if (fromPhone != null) return fromPhone;
    } catch (_) {}
    return defaultCountryDialCodeFallback;
  }

  _LinkEntryDraft _phoneDraftFromValue({
    required String id,
    required String name,
    required String value,
    required String logo,
    required bool isPublic,
    required CountryDialCode defaultDial,
  }) {
    final matched = findCountryByPhone(value);
    final dial = matched ?? defaultDial;
    var local = value.trim();
    if (matched != null) {
      final digits = PhoneUtils.digitsOnly(local);
      final cc = PhoneUtils.digitsOnly(matched.code);
      if (digits.startsWith(cc) && digits.length > cc.length) {
        local = digits.substring(cc.length);
      }
    }
    return _LinkEntryDraft(
      id: id,
      name: name,
      value: local,
      logo: logo,
      isPublic: isPublic,
      dialCountry: dial,
    );
  }

  List<_LinkEntryDraft> _draftsFromLink(
    SocialLink? link, {
    bool isPhone = false,
    CountryDialCode? defaultDial,
  }) {
    final fallback = defaultDial ?? defaultCountryDialCodeFallback;
    if (link == null) {
      return [_LinkEntryDraft(dialCountry: isPhone ? fallback : null)];
    }
    final existing = link.entries
        ?.where((e) => e.value.trim().isNotEmpty)
        .toList();
    if (existing != null && existing.isNotEmpty) {
      return existing.map((e) {
        if (!isPhone) {
          return _LinkEntryDraft(
            id: e.id,
            name: e.name,
            value: e.value,
            logo: e.logo ?? '',
            isPublic: e.isPublic,
          );
        }
        return _phoneDraftFromValue(
          id: e.id,
          name: e.name,
          value: e.value,
          logo: e.logo ?? '',
          isPublic: e.isPublic,
          defaultDial: fallback,
        );
      }).toList();
    }
    if (isPhone) {
      return [
        _phoneDraftFromValue(
          id: link.id,
          name: '',
          value: link.value,
          logo: '',
          isPublic: link.isPublic,
          defaultDial: fallback,
        ),
      ];
    }
    return [
      _LinkEntryDraft(
        id: link.id,
        name: '',
        value: link.value,
        logo: '',
        isPublic: link.isPublic,
      ),
    ];
  }

  List<LinkEntry> _entriesFromDrafts(
    List<_LinkEntryDraft> drafts, {
    bool isPhone = false,
  }) {
    return drafts
        .map((d) => d.toEntry(isPhone: isPhone))
        .where((e) => e.value.isNotEmpty)
        .map(
          (e) => LinkEntry(
            id: e.id,
            name: e.name.isNotEmpty ? e.name : e.value,
            value: e.value,
            logo: e.logo,
            isPublic: e.isPublic,
          ),
        )
        .toList();
  }

  /// Link-level public if any child entry is public.
  bool _linkPublicFromEntries(List<LinkEntry> entries) =>
      entries.any((e) => e.isPublic);

  Widget _buildMultiEntryEditors({
    required BuildContext context,
    required List<_LinkEntryDraft> drafts,
    required String valueHint,
    required TextInputType keyboardType,
    required VoidCallback onChanged,
  }) {
    final isPhone = keyboardType == TextInputType.phone;
    final defaultDial = isPhone ? _defaultDialCountry(context) : null;
    if (isPhone && defaultDial != null) {
      for (final d in drafts) {
        d.dialCountry ??= defaultDial;
      }
    }

    void addEntry() {
      drafts.add(
        _LinkEntryDraft(
          dialCountry: isPhone
              ? (drafts.isNotEmpty
                    ? (drafts.last.dialCountry ?? defaultDial)
                    : defaultDial)
              : null,
        ),
      );
      onChanged();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Enter the name & phone number below the feild',
                style: WaUi.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _addEntryCircleButton(addEntry),
          ],
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < drafts.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          _buildEntryEditorRow(
            context: context,
            draft: drafts[i],
            index: i,
            valueHint: valueHint,
            keyboardType: keyboardType,
            canRemove: true,
            onRemove: () {
              drafts[i].dispose();
              drafts.removeAt(i);
              if (drafts.isEmpty) {
                drafts.add(
                  _LinkEntryDraft(dialCountry: isPhone ? defaultDial : null),
                );
              }
              onChanged();
            },
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }

  Widget _buildEntryEditorRow({
    required BuildContext context,
    required _LinkEntryDraft draft,
    required int index,
    required String valueHint,
    required TextInputType keyboardType,
    required bool canRemove,
    required VoidCallback onRemove,
    required VoidCallback onChanged,
  }) {
    // Figma: entry cards use person silhouette unless user picks a photo —
    // never fall back to the platform (WhatsApp/Facebook) logo.
    final displayLogo = draft.logo;
    final isPhone = keyboardType == TextInputType.phone;
    final dial = isPhone
        ? (draft.dialCountry ?? _defaultDialCountry(context))
        : null;
    final phoneHint = isPhone
        ? (valueHint.trim().isEmpty ? '202 555 0147' : valueHint)
        : valueHint;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5EA), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () async {
                  final picked = await _pickLogoBase64();
                  if (picked.isNotEmpty) {
                    draft.logo = picked;
                    onChanged();
                  }
                },
                child: _selectedEntryAvatar(displayLogo),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _sheetTextField(
                  draft.nameController,
                  context.l10n.name,
                  TextInputType.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isPhone && dial != null)
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: BarqodyChrome.fieldFill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () async {
                      final selected = await showCountryPickerSheet(
                        context,
                        selectedIso: dial.iso,
                      );
                      if (selected != null) {
                        draft.dialCountry = selected;
                        onChanged();
                      }
                    },
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: Text(
                        dial.code,
                        style: WaUi.body.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 18,
                    color: const Color(0xFFD1D1D6),
                  ),
                  Expanded(
                    child: TextField(
                      controller: draft.valueController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      decoration: InputDecoration(
                        hintText: phoneHint,
                        hintStyle: const TextStyle(
                          fontSize: 15,
                          color: BarqodyChrome.secondaryText,
                        ),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            TextField(
              controller: draft.valueController,
              keyboardType: keyboardType,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              decoration: _barqodyFieldDecoration(hintText: phoneHint),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Public',
                style: WaUi.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.black,
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: draft.isPublic,
                activeColor: Colors.white,
                activeTrackColor: Colors.black,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFE5E5EA),
                onChanged: (val) {
                  draft.isPublic = val;
                  onChanged();
                },
              ),
              const Spacer(),
              if (canRemove) _deleteCircleButton(onRemove),
            ],
          ),
        ],
      ),
    );
  }

  /// Rounded-square avatar for a multi-entry row (Create New Link reference).
  Widget _selectedEntryAvatar(String logo, {double size = 48}) {
    const radius = 12.0;
    Widget content;
    if (logo.isEmpty) {
      content = Container(
        color: const Color(0xFF3A3A3C),
        alignment: Alignment.center,
        child: Image.asset(
          'assets/images/png/person-icon.png',
          width: size * 0.42,
          height: size * 0.42,
          color: Colors.white,
          errorBuilder: (_, __, ___) => Icon(
            Icons.person,
            size: size * 0.48,
            color: Colors.white,
          ),
        ),
      );
    } else if (logo.startsWith('http://') || logo.startsWith('https://')) {
      content = CachedNetworkImage(
        imageUrl: logo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        useOldImageOnUrlChange: true,
        errorWidget: (_, __, ___) =>
            Container(color: const Color(0xFF3A3A3C)),
        placeholder: (_, __) => Container(color: const Color(0xFF3A3A3C)),
      );
    } else {
      try {
        content = Image.memory(
          base64Decode(logo),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(color: const Color(0xFF3A3A3C)),
        );
      } catch (_) {
        content = Container(color: const Color(0xFF3A3A3C));
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: size, height: size, child: content),
    );
  }

  Future<bool> _showNewTemplateLinkBottomSheet(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider,
  ) async {
    final isPhone = _keyboardTypeFor(template.fieldType) == TextInputType.phone;
    final drafts = <_LinkEntryDraft>[
      _LinkEntryDraft(
        dialCountry: isPhone ? _defaultDialCountry(context) : null,
      ),
    ];

    final result = await showAppModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> doSave() async {
              final entries = _entriesFromDrafts(drafts, isPhone: isPhone);
              if (entries.isEmpty) return;
              await provider.addTemplateLink(
                template,
                entries.first.value,
                _linkPublicFromEntries(entries),
                context,
                entries: entries,
              );
              Navigator.pop(ctx, false);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.9,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(BarqodyChrome.sheetRadius),
                  ),
                ),
                padding: const EdgeInsets.only(top: 10, bottom: 14),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SheetHeader(
                        title: ctx.l10n.createNewLink,
                        onBack: () => Navigator.pop(ctx, true),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                _buildTemplateLogo(
                                  template.logo,
                                  size: 48,
                                  isPro: template.isPro,
                                  context: context,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    height: 48,
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: BarqodyChrome.fieldFill,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      template.label,
                                      style: WaUi.body.copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildMultiEntryEditors(
                              context: context,
                              drafts: drafts,
                              valueHint: template.fieldLabel,
                              keyboardType:
                                  _keyboardTypeFor(template.fieldType),
                              onChanged: () => setState(() {}),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: PillButton(
                                    label: context.l10n.cancel,
                                    filled: false,
                                    onPressed: () => Navigator.pop(ctx, true),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: PillButton(
                                    label: context.l10n.save,
                                    onPressed: doSave,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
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
    return result == true;
  }

  Widget _sheetCheckButton(VoidCallback onTap) {
    return Material(
      color: Colors.black,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Image.asset(
              'assets/images/png/check-icon-1.png',
              width: 16,
              height: 16,
              color: Colors.white,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.check,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// App-bar delete for the whole social link (Link Settings).
  Widget _sheetDeleteLinkButton(VoidCallback onTap) {
    return Material(
      color: const Color(0xFFFF3B30),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Image.asset(
              'assets/images/png/trash-bin-icon.png',
              width: 20,
              height: 20,
              color: Colors.white,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.delete_outline,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextInputType _keyboardTypeFor(String fieldType) {
    switch (fieldType) {
      case 'phone':
        return TextInputType.phone;
      case 'email':
        return TextInputType.emailAddress;
      case 'url':
        return TextInputType.url;
      default:
        return TextInputType.text;
    }
  }

  void _showNewLinkBottomSheet(
    BuildContext context,
    SocialPlatform platform,
    ProfileProvider provider,
  ) {
    final usernameController = TextEditingController();
    bool showLink = true;

    showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> doSave() async {
              final value = usernameController.text.trim();
              if (value.isEmpty) return;
              await provider.addSocialLink(platform, value, showLink, context);
              Navigator.pop(ctx);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(BarqodyChrome.sheetRadius),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SheetDragHandle(),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          CircleBackButton(onTap: () => Navigator.pop(ctx)),
                          Expanded(
                            child: Text(
                              ctx.l10n.createNewLink,
                              textAlign: TextAlign.center,
                              style: WaUi.toolsTitleOf(
                                size: 20,
                                weight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Icon + Label row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: Image.asset(
                            SocialLink.getAssetPath(platform),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.link, size: 28),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 48,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: BarqodyChrome.fieldFill,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  SocialLink.getPlatformName(platform),
                                  style: WaUi.body.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ctx.l10n.setTextUnderTheLinkIcon,
                                style: WaUi.body.copyWith(
                                  fontSize: 13,
                                  color: BarqodyChrome.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Username field
                    _sheetTextField(
                      usernameController,
                      '${SocialLink.getPlatformName(platform)} username',
                      TextInputType.text,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.enterYourPlatformUsername(
                        SocialLink.getPlatformName(platform),
                      ),
                      style: WaUi.body.copyWith(
                        fontSize: 13,
                        color: BarqodyChrome.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _showPublicToggle(
                      context: context,
                      isDark: false,
                      value: showLink,
                      onChanged: (val) => setState(() => showLink = val),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ctx.l10n.whenTurnedOffThisLinkWontBeShownOnYourProfile,
                      textAlign: TextAlign.center,
                      style: WaUi.body.copyWith(
                        fontSize: 13,
                        color: BarqodyChrome.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: PillButton(
                            label: context.l10n.cancel,
                            filled: false,
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PillButton(
                            label: context.l10n.save,
                            onPressed: doSave,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Menu / Services / Products / Portfolio → type-specific website setup,
  /// then manage items with the existing catalog sheet.
  Future<void> _openTypedWebsiteFromCatalogTemplate(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider,
  ) async {
    final ok = await ensureBusinessProfileComplete(context);
    if (!ok || !context.mounted) return;

    final catalogType = _resolveCatalogType(null, template, provider);
    final websiteType = websiteTypeFromCatalogType(catalogType);
    if (!ReleaseFeatures.isCatalogOrWebsiteTypeEnabled(websiteType)) {
      return;
    }

    final repo = BusinessWebsiteRepo();
    final mineRes = await repo.getMine(websiteType: websiteType);
    if (!context.mounted) return;

    final website =
        mineRes.success ? repo.parseWebsite(mineRes.data) : null;

    if (website != null) {
      await provider.addBusinessWebsiteLink(
        template: template,
        publicUrl: website.resolvedPublicUrl,
        context: context,
        websiteType: websiteType,
        catalogType: catalogType,
        isPublic: website.isPublished,
      );
      if (!context.mounted) return;
      await Navigator.push(
        context,
        AppPageRoute(
          builder: (_) => BusinessWebsiteSettingsScreen(
            initialWebsite: website,
            linkTemplate: template,
          ),
        ),
      );
      return;
    }

    final profile = provider.profile;
    final resolvedType = resolveBusinessTypeForRouting(
      businessType: profile.businessType,
      businessCategory: profile.businessCategory,
    );
    await Navigator.push(
      context,
      AppPageRoute(
        builder: (_) => BusinessWebsiteSetupScreen(
          linkTemplate: template,
          websiteType: websiteType,
          businessType: resolvedType.isEmpty ? null : resolvedType,
        ),
      ),
    );
  }

  Future<void> _openBusinessWebsiteFromTemplate(
    BuildContext context,
    LinkTemplate template,
    ProfileProvider provider,
  ) async {
    // Legacy entry — redirect to menu-type flow.
    await _openTypedWebsiteFromCatalogTemplate(
      context,
      template,
      provider,
    );
  }

  Future<void> _showBusinessWebsiteLinkBottomSheet(
    BuildContext context,
    SocialLink link,
    ProfileProvider provider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool showLink = link.isPublic;

    return showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111111) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SheetHeader(
                      title: link.platformName.isNotEmpty
                          ? link.platformName
                          : 'Business Website',
                      padHorizontal: false,
                      onBack: () => Navigator.pop(ctx),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: WaUi.primaryButtonHeight,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Launcher.openLink(link, context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlack,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Open website',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: WaUi.primaryButtonHeight,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            AppPageRoute(
                              builder: (_) =>
                                  const BusinessWebsiteSettingsScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlack,
                          side: const BorderSide(color: AppTheme.primaryBlack),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Manage website',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.showLink),
                      value: showLink,
                      onChanged: (value) {
                        setState(() => showLink = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _deleteCircleButton(() async {
                          await provider.deleteSocialLink(link.id, context);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: WaUi.primaryButtonHeight,
                            child: ElevatedButton(
                              onPressed: () async {
                                final updated = link.copyWith(
                                  isPublic: showLink,
                                  isActive: true,
                                );
                                final links = List<SocialLink>.from(
                                  provider.profile.socialLinks,
                                );
                                final index = links.indexWhere(
                                  (item) => item.id == link.id,
                                );
                                if (index != -1) {
                                  links[index] = updated;
                                  await provider.updateLinks(
                                    links: links,
                                    context: context,
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlack,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                context.l10n.save,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showGalleryLinkBottomSheet(
    BuildContext context,
    SocialLink link,
    ProfileProvider provider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool showLink = link.isPublic;

    return showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111111) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SheetHeader(
                      title: context.l10n.profileTabGallery,
                      padHorizontal: false,
                      onBack: () => Navigator.pop(ctx),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: WaUi.primaryButtonHeight,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            AppPageRoute(
                              builder: (_) => GalleryLinkScreen(
                                items: provider.profile.gallery,
                                isOwner: true,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlack,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          context.l10n.profileTabGallery,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.l10n.showLink),
                      value: showLink,
                      onChanged: (value) {
                        setState(() => showLink = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _deleteCircleButton(() async {
                          await provider.deleteSocialLink(link.id, context);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: WaUi.primaryButtonHeight,
                            child: ElevatedButton(
                              onPressed: () async {
                                final updated = link.copyWith(
                                  isPublic: showLink,
                                  isActive: true,
                                );
                                final links = List<SocialLink>.from(
                                  provider.profile.socialLinks,
                                );
                                final index = links.indexWhere(
                                  (item) => item.id == link.id,
                                );
                                if (index != -1) {
                                  links[index] = updated;
                                  await provider.updateLinks(
                                    links: links,
                                    context: context,
                                  );
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryBlack,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                context.l10n.save,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> showExistingLinkBottomSheet(
    BuildContext context,
    SocialLink link,
    ProfileProvider provider,
  ) async {
    // Prefer latest provider copy + cached multi-entries.
    for (final item in provider.profile.socialLinks) {
      if (item.id == link.id ||
          (link.templateId != null &&
              link.templateId!.isNotEmpty &&
              item.templateId == link.templateId)) {
        link = item;
        break;
      }
    }
    link = await LinkEntriesCache.resolve(
      link,
      userId: provider.profile.id ?? '',
    );

    final catalogTemplate = _findLinkTemplate(link, provider);

    if (link.isGalleryLink ||
        (catalogTemplate != null && isGalleryLinkTemplate(catalogTemplate))) {
      await _showGalleryLinkBottomSheet(context, link, provider);
      return false;
    }

    if (link.isBusinessWebsiteLink ||
        (catalogTemplate != null &&
            isBusinessWebsiteLinkTemplate(catalogTemplate))) {
      await _showBusinessWebsiteLinkBottomSheet(context, link, provider);
      return false;
    }

    final isCatalog = link.isCatalogLink ||
        catalogTemplate?.actionType == 'menu_catalog' ||
        link.url?.startsWith('catalog:') == true;

    if (link.isDocumentLink ||
        (catalogTemplate != null &&
            isDocumentsLinkTemplate(catalogTemplate))) {
      await Navigator.push(
        context,
        AppPageRoute(
          builder: (_) => DocumentLinkFormScreen(
            provider: provider,
            template: catalogTemplate ?? documentsLinkTemplate(),
            existingLink: link,
          ),
        ),
      );
      return false;
    }

    if (isCatalog) {
      await _openCatalogLinkEditor(
        context,
        link,
        provider,
        template: catalogTemplate,
      );
      return false;
    }

    final isCustomLink =
        link.isCustom ||
        (catalogTemplate?.isSystem == true &&
            catalogTemplate!.label.toLowerCase().contains('custom'));
    final template = LinkTemplate(
      id: link.templateId ?? '',
      categoryId: '',
      label: catalogTemplate?.label ?? link.platformName,
      fieldType:
          catalogTemplate?.fieldType ??
          link.fieldType ??
          (link.bankDetails != null
              ? 'bank'
              : link.contactCard != null
              ? 'contact_card'
              : 'url'),
      fieldLabel: catalogTemplate?.fieldLabel ?? link.fieldLabel ?? context.l10n.link,
      prefix: '',
      logo: link.logoUrl ?? catalogTemplate?.logo ?? '',
      isPro: false,
      isFeatured: false,
      isSystem: isCustomLink,
      actionType:
          catalogTemplate?.actionType ??
          (link.contactCard != null ? 'contact_card' : 'link'),
    );

    if (template.actionType == 'contact_card') {
      return contact_card.showContactCardBottomSheet(
        context,
        template,
        provider,
        existingLink: link,
      );
    }

    if (template.fieldType == 'bank') {
      return _showBankTemplateBottomSheet(
        context,
        template,
        provider,
        allowCustomMeta: isCustomLink,
        existingLink: link,
      );
    }

    if (isCustomLink) {
      return _showCustomTemplateBottomSheet(
        context,
        template,
        provider,
        existingLink: link,
      );
    }

    final isPhone =
        _keyboardTypeFor(link.fieldType ?? 'text') == TextInputType.phone;
    final drafts = _draftsFromLink(
      link,
      isPhone: isPhone,
      defaultDial: _defaultDialCountry(context),
    );

    final result = await showAppModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> doSave() async {
              final entries = _entriesFromDrafts(drafts, isPhone: isPhone);
              if (entries.isEmpty) return;
              final showLink = _linkPublicFromEntries(entries);
              if (link.templateId?.isNotEmpty == true) {
                await provider.updateTemplateLink(
                  link,
                  entries.first.value,
                  showLink,
                  context,
                  entries: entries,
                );
              } else {
                final updated = List<SocialLink>.from(
                  provider.profile.socialLinks,
                );
                final idx = updated.indexWhere((item) => item.id == link.id);
                if (idx != -1) {
                  updated[idx] = link.copyWith(
                    value: entries.first.value,
                    entries: entries,
                    isPublic: showLink,
                    isActive: true,
                  );
                  await provider.updateLinks(
                    links: updated,
                    context: context,
                  );
                }
              }
              Navigator.pop(ctx, false);
            }

            Future<void> doDeleteLink() async {
              await provider.deleteSocialLink(link.id, context);
              if (ctx.mounted) Navigator.pop(ctx, false);
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.9,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(BarqodyChrome.sheetRadius),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SheetDragHandle(),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            CircleBackButton(
                              onTap: () => Navigator.pop(ctx, true),
                            ),
                            Expanded(
                              child: Text(
                                ctx.l10n.linkSettings,
                                textAlign: TextAlign.center,
                                style: WaUi.toolsTitleOf(
                                  size: 20,
                                  weight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            _sheetDeleteLinkButton(doDeleteLink),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: LinkPlatformIcon(
                              link: link,
                              size: 48,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              height: 48,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: BarqodyChrome.fieldFill,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                link.platformName,
                                style: WaUi.body.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildMultiEntryEditors(
                        context: context,
                        drafts: drafts,
                        valueHint: link.fieldLabel ??
                            '${SocialLink.getPlatformName(link.platform)} username',
                        keyboardType: _keyboardTypeFor(
                          link.fieldType ?? 'text',
                        ),
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: PillButton(
                              label: context.l10n.cancel,
                              filled: false,
                              onPressed: () => Navigator.pop(ctx, true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PillButton(
                              label: context.l10n.save,
                              onPressed: doSave,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    return result == true;
  }
}
