import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tapni_app/helper/image_helper.dart';
import 'package:tapni_app/helper/link_catalog_cache.dart';
import 'package:tapni_app/helper/link_entries_cache.dart';
import 'package:tapni_app/utils/catalog_helper.dart' show catalogTypesMatch;
import 'package:tapni_app/models/gallery_item.dart';
import 'package:tapni_app/models/profile.dart';
import 'package:tapni_app/models/business_card_design.dart';
import 'package:tapni_app/models/catalog_item.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/models/link_template.dart';
import 'package:tapni_app/models/card_template.dart';
import 'package:tapni_app/models/user_custom_card.dart';
import 'package:tapni_app/services/mock_data_service.dart';
import 'package:tapni_app/repository/auth_repo.dart';
import 'package:tapni_app/utils/api_handler.dart';
import 'package:tapni_app/utils/business_features.dart';
import 'package:tapni_app/utils/card_template_catalog.dart';
import 'package:tapni_app/utils/constant.dart';
import 'package:tapni_app/utils/money_format.dart';
import 'package:tapni_app/utils/preference_helper.dart';
import 'package:tapni_app/models/stored_account.dart';
import 'package:tapni_app/services/account_storage.dart';

import '../widgets/loading_widget.dart';

class ProfileProvider extends ChangeNotifier {
  late UserProfile _profile;
  int _selectedTemplateIndex = 1; // Default to Charcoal
  String _activeCardId = UserCustomCard.primaryId;
  static const _activeCardPrefKey = 'active_card_id';

  bool _isEditingProfile = false;
  bool get isEditingProfile => _isEditingProfile;
  bool _isGalleryUploading = false;
  bool get isGalleryUploading => _isGalleryUploading;
  static const galleryMaxItems = 50;

  void setEditingProfile(bool val) {
    _isEditingProfile = val;
    notifyListeners();
  }

  VoidCallback? onSaveTriggered;

  void triggerSave() {
    if (onSaveTriggered != null) {
      onSaveTriggered!();
    }
  }

  final List<CardTemplate> templates = CardTemplateCatalog.all;

  bool _isProUser = false;
  bool _isLoading = false;
  bool _hasFetchedProfile = false;
  bool _profileLoaded = false;
  bool _isLinkCatalogLoading = false;
  List<LinkCategory> _linkCatalog = [];

  bool get isLoading => _isLoading;
  /// False until the first [fetchProfile] attempt finishes (success or failure).
  bool get hasFetchedProfile => _hasFetchedProfile;
  /// True when profile data is available (network or local cache).
  bool get hasLoadedProfile => _profileLoaded;
  bool get isLinkCatalogLoading => _isLinkCatalogLoading;
  List<LinkCategory> get linkCatalog => _linkCatalog;

  static String _profileCacheKey(String userId) => 'profile_cache_v1_$userId';

  ProfileProvider() {
    _profile = MockDataService.getInitialProfile();
    _restoreCachedProfile();
    _restoreCachedLinkCatalog();
  }

  void _restoreCachedLinkCatalog() {
    final cached = LinkCatalogCache.loadSync();
    if (cached.isEmpty) return;
    _linkCatalog = cached;
  }

  void _restoreCachedProfile() {
    final account = AccountStorage.getActiveAccount();
    if (account == null) return;

    if (account.userId != 'legacy') {
      final raw = SharedPrefHelper.getObject(_profileCacheKey(account.userId));
      if (raw is Map) {
        try {
          final map = Map<String, dynamic>.from(raw);
          final user = map.containsKey('user')
              ? Map<String, dynamic>.from(map['user'] as Map)
              : map;
          _profile = UserProfile.fromApiJson(user);
          _isProUser = _profile.isPro;
          _selectedTemplateIndex =
              CardTemplateCatalog.indexById(_profile.cardTemplateId);
          _profileLoaded = true;
          _hasFetchedProfile = true;
          return;
        } catch (_) {}
      }
    }

    _hydrateFromAccount(account);
  }

  void _hydrateFromAccount(StoredAccount? account) {
    if (account == null) return;
    _profile = _profile.copyWith(
      id: account.userId != 'legacy' ? account.userId : _profile.id,
      name: account.name.isNotEmpty ? account.name : _profile.name,
      email: account.email.isNotEmpty ? account.email : _profile.email,
      phone: account.phone ?? _profile.phone,
      username: account.username ?? _profile.username,
      profilePhotoUrl: account.profilePhoto ?? _profile.profilePhotoUrl,
    );
    // Account meta alone is not a full profile — only API / JSON cache counts.
  }

  void refreshLocalProfile() {
    final previousName = _profile.name;
    final previousPhoto = _profile.profilePhotoUrl;
    if (!_profileLoaded) {
      _restoreCachedProfile();
    } else if (_profile.name.isEmpty ||
        (_profile.profilePhotoUrl?.isEmpty ?? true)) {
      _hydrateFromAccount(AccountStorage.getActiveAccount());
    }
    if (_profile.name != previousName ||
        _profile.profilePhotoUrl != previousPhoto) {
      notifyListeners();
    }
  }

  Future<void> _saveProfileCache(Map<String, dynamic> userJson) async {
    final userId =
        userJson['_id']?.toString() ?? userJson['id']?.toString() ?? _profile.id;
    if (userId == null || userId.isEmpty) return;
    await SharedPrefHelper.putObject(_profileCacheKey(userId), userJson);
  }

  void clearData() {
    final userId = _profile.id ?? AccountStorage.getActiveAccount()?.userId;
    if (userId != null && userId.isNotEmpty) {
      SharedPrefHelper.remove(_profileCacheKey(userId));
    }
    _profile = MockDataService.getInitialProfile();
    _isProUser = false;
    _hasFetchedProfile = false;
    _profileLoaded = false;
    _isEditingProfile = false;
    _linkCatalog.clear();
    _selectedTemplateIndex = 1;
    _activeCardId = UserCustomCard.primaryId;
    SharedPrefHelper.remove(_activeCardPrefKey);
    notifyListeners();
  }

  void _loadActiveCardId() {
    final saved = SharedPrefHelper.getString(_activeCardPrefKey);
    if (saved.isNotEmpty) {
      _activeCardId = saved;
    }
  }

  Future<void> _persistActiveCardId() async {
    await SharedPrefHelper.putString(_activeCardPrefKey, _activeCardId);
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _loadActiveCardId();
    notifyListeners();

    try {
      final repo = AuthRepo();
      final response = await repo.profile();

      if (response.success && response.data != null) {
        final data = response.data;
        try {
          Map<String, dynamic>? userJson;
          if (data is Map<String, dynamic> && data.containsKey('user')) {
            userJson = Map<String, dynamic>.from(
              data['user'] as Map<String, dynamic>,
            );
            _profile = UserProfile.fromApiJson(userJson);
            _isProUser = _profile.isPro;
            _selectedTemplateIndex =
                CardTemplateCatalog.indexById(_profile.cardTemplateId);
            _ensureActiveCardExists();
          } else if (data is Map<String, dynamic>) {
            userJson = data;
            _profile = UserProfile.fromApiJson(data);
            _isProUser = _profile.isPro;
            _selectedTemplateIndex =
                CardTemplateCatalog.indexById(_profile.cardTemplateId);
            _ensureActiveCardExists();
          }
          if (userJson != null) {
            await _saveProfileCache(userJson);
          }
          _profile = _profile.copyWith(
            socialLinks: await LinkEntriesCache.apply(
              _linkEntriesCacheKey(_profile),
              _profile.socialLinks,
            ),
          );
          await AccountStorage.updateActiveProfileMeta(
            userId: _profile.id,
            name: _profile.name,
            email: _profile.email,
            phone: _profile.phone,
            username: _profile.username,
            profilePhoto: _profile.profilePhotoUrl,
          );
          _profileLoaded = true;
        } catch (e) {
          // Keep cached profile if mapping fails.
        }
      } else if (!_profileLoaded) {
        _hydrateFromAccount(AccountStorage.getActiveAccount());
      }
      profileScore();
    } finally {
      _hasFetchedProfile = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchLinkCatalog() async {
    // Disk cache → memory before network so cold start shows admin logos.
    if (_linkCatalog.isEmpty) {
      final cached = LinkCatalogCache.loadSync();
      if (cached.isNotEmpty) {
        _linkCatalog = cached;
        notifyListeners();
      }
    }

    // Keep existing logos visible on background refresh — only show loading
    // shimmer when we have nothing cached yet.
    final hadCatalog = _linkCatalog.isNotEmpty;
    if (!hadCatalog) {
      _isLinkCatalogLoading = true;
      notifyListeners();
    }

    try {
      final repo = AuthRepo();
      final response = await repo.linkCatalog();

      if (response.success && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        // Use admin/API catalog only — do not inject client-side stub templates.
        _linkCatalog = (data['categories'] as List<dynamic>? ?? [])
            .map((item) => LinkCategory.fromJson(item as Map<String, dynamic>))
            .where((category) => category.templates.isNotEmpty)
            .toList();
        await LinkCatalogCache.save(_linkCatalog);
      }
    } finally {
      _isLinkCatalogLoading = false;
      notifyListeners();
    }
  }

  LinkTemplate? findCatalogTemplate({
    String? templateId,
    String? label,
    String? type,
  }) {
    final id = templateId?.trim() ?? '';
    if (id.isNotEmpty) {
      for (final category in _linkCatalog) {
        for (final template in category.templates) {
          if (template.id == id) return template;
        }
      }
    }

    final name = (label ?? '').trim().toLowerCase();
    final typeKey = (type ?? '').trim().toLowerCase();
    LinkTemplate? byType;
    LinkTemplate? byName;

    for (final category in _linkCatalog) {
      for (final template in category.templates) {
        final templateLabel = template.label.toLowerCase();
        if (name.isNotEmpty && templateLabel == name) return template;
        if (typeKey.isNotEmpty &&
            template.fieldType.toLowerCase() == typeKey) {
          byType ??= template;
        }
        if (name.isNotEmpty &&
            name.length >= 4 &&
            (templateLabel.contains(name) || name.contains(templateLabel))) {
          byName ??= template;
        }
      }
    }
    return byType ?? byName;
  }

  String? catalogLogoFor(SocialLink link) {
    if (link.isGalleryLink) {
      for (final category in _linkCatalog) {
        for (final template in category.templates) {
          if (!isGalleryLinkTemplate(template)) continue;
          final logo = template.logo.trim();
          if (logo.startsWith('http://') || logo.startsWith('https://')) {
            return logo;
          }
        }
      }
    }

    final isGenericCustom = link.platform == SocialPlatform.wave &&
        (link.templateId == null || link.templateId!.isEmpty);
    final template = findCatalogTemplate(
      templateId: link.templateId,
      label: link.customLabel ?? SocialLink.getPlatformName(link.platform),
      type: isGenericCustom ? null : (link.fieldType ?? link.apiType),
    );
    final logo = template?.logo.trim() ?? '';
    if (logo.startsWith('http://') || logo.startsWith('https://')) {
      return logo;
    }
    return null;
  }

  UserProfile get profile => _profile;
  int get selectedTemplateIndex => _selectedTemplateIndex;
  CardTemplate get currentTemplate => templates[_selectedTemplateIndex];
  bool get isProUser => _isProUser;
  String get activeCardId => _activeCardId;
  List<UserCustomCard> get customCards => _profile.customCards;

  CardDisplayData get primaryCardDisplay {
    final username = _profile.username ?? '';
    final allLinkIds = _profile.socialLinks
        .where((l) => l.isActive)
        .map((l) => l.id)
        .toList();
    return CardDisplayData(
      id: UserCustomCard.primaryId,
      title: 'Main Card',
      // Profile name is canonical; businessName is kept in sync on save.
      name: _profile.name.isNotEmpty
          ? _profile.name
          : (_profile.businessName ?? ''),
      subtitle: _profile.designation.isNotEmpty
          ? _profile.designation
          : (_profile.company.isNotEmpty ? _profile.company : null),
      bio: _profile.bio.isNotEmpty ? _profile.bio : null,
      template: currentTemplate,
      profilePhotoUrl: _profile.profilePhotoUrl,
      coverPhotoUrl: null,
      enabledLinkIds: allLinkIds,
      profileUrl: username.isNotEmpty
          ? '${Constants.appDomain}/$username'
          : Constants.appDomain,
      isPrimary: true,
      printDesign: _profile.cardPrintDesign,
    );
  }

  List<CardDisplayData> get allCardDisplays {
    final username = _profile.username ?? '';
    final cards = <CardDisplayData>[primaryCardDisplay];
    for (final card in _profile.customCards) {
      cards.add(_displayForCustomCard(card, username));
    }
    return cards;
  }

  CardDisplayData get activeCardDisplay {
    if (_activeCardId == UserCustomCard.primaryId) {
      return primaryCardDisplay;
    }
    for (final card in _profile.customCards) {
      if (card.id == _activeCardId) {
        return _displayForCustomCard(card, _profile.username ?? '');
      }
    }
    return primaryCardDisplay;
  }

  CardDisplayData _displayForCustomCard(UserCustomCard card, String username) {
    final enabledIds = card.enabledLinkIds.isEmpty
        ? _profile.socialLinks
            .where((l) => l.isActive)
            .map((l) => l.id)
            .toList()
        : card.enabledLinkIds;
    return CardDisplayData(
      id: card.id,
      title: card.title,
      name: card.displayName,
      subtitle: card.subtitle,
      bio: card.bio,
      template: card.effectiveTemplate(),
      profilePhotoUrl: card.profilePhotoUrl ?? _profile.profilePhotoUrl,
      coverPhotoUrl: card.coverPhotoUrl,
      enabledLinkIds: enabledIds,
      profileUrl: card.profileUrl(username),
      isPrimary: false,
      printDesign: card.design,
    );
  }

  void _ensureActiveCardExists() {
    if (_activeCardId == UserCustomCard.primaryId) return;
    final exists = _profile.customCards.any((c) => c.id == _activeCardId);
    if (!exists) {
      _activeCardId = UserCustomCard.primaryId;
      _persistActiveCardId();
    }
  }

  Future<void> setActiveCard(String cardId) async {
    _activeCardId = cardId;
    await _persistActiveCardId();
    notifyListeners();
  }

  Future<bool> saveCustomCards(List<UserCustomCard> cards) async {
    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: {
          'customCards': cards.map((c) => c.toJson()).toList(),
        },
      );

      if (response.success) {
        _profile = _profile.copyWith(customCards: cards);
        _ensureActiveCardExists();
        notifyListeners();
        return true;
      }
    } catch (_) {}

    _profile = _profile.copyWith(customCards: cards);
    _ensureActiveCardExists();
    notifyListeners();
    return false;
  }

  Future<bool> addCustomCard(UserCustomCard card) async {
    final updated = [..._profile.customCards, card];
    final saved = await saveCustomCards(updated);
    if (saved) {
      await setActiveCard(card.id);
    }
    return saved;
  }

  Future<bool> updateCustomCard(UserCustomCard card) async {
    final updated = _profile.customCards
        .map((c) => c.id == card.id ? card : c)
        .toList();
    return saveCustomCards(updated);
  }

  Future<bool> deleteCustomCard(String cardId) async {
    // Keep at least one card (primary main card).
    if (allCardDisplays.length <= 1) return false;
    if (cardId == UserCustomCard.primaryId) return false;

    final updated =
        _profile.customCards.where((c) => c.id != cardId).toList();
    if (_activeCardId == cardId) {
      _activeCardId = UserCustomCard.primaryId;
      await _persistActiveCardId();
    }
    return saveCustomCards(updated);
  }

  /// Save Canva-style print design for primary or a custom card.
  /// When [createNewCard] is true, creates a new custom card with this design.
  Future<bool> savePrintDesign({
    required BusinessCardDesign design,
    required String cardId,
    bool createNewCard = false,
  }) async {
    try {
      if (createNewCard) {
        final id = (cardId.isEmpty ||
                cardId == UserCustomCard.primaryId ||
                cardId == 'preview')
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : cardId;
        final displayName = design.textForField('name')?.trim();
        final title = design.textForField('company')?.trim();
        final subtitle = design.textForField('title')?.trim();
        final username = _profile.username ?? '';
        final designToSave = design.copy();
        designToSave.setQrData(
          username.isNotEmpty
              ? '${Constants.appDomain}/$username?card=$id'
              : Constants.appDomain,
        );
        final card = UserCustomCard(
          id: id,
          title: (title != null && title.isNotEmpty) ? title : 'My Card',
          displayName: (displayName != null && displayName.isNotEmpty)
              ? displayName
              : (_profile.name.isNotEmpty ? _profile.name : 'My Name'),
          subtitle: (subtitle != null && subtitle.isNotEmpty) ? subtitle : null,
          cardTemplateId: CardTemplateCatalog.defaultTemplateId,
          design: designToSave,
          enabledLinkIds: _profile.socialLinks
              .where((l) => l.isActive)
              .map((l) => l.id)
              .toList(),
          enabledEntryIds: _profile.socialLinks
              .where((l) => l.isActive && l.hasMultipleEntries)
              .expand((l) => l.effectiveEntries.map((e) => e.id))
              .toList(),
        );
        return addCustomCard(card);
      }

      final repo = AuthRepo();
      if (cardId == UserCustomCard.primaryId || cardId.isEmpty) {
        final response = await repo.updateProfile(
          jsonBody: {'cardPrintDesign': design.toJson()},
        );
        if (response.success) {
          _profile = _profile.copyWith(cardPrintDesign: design.copy());
          notifyListeners();
          return true;
        }
        _profile = _profile.copyWith(cardPrintDesign: design.copy());
        notifyListeners();
        return false;
      }

      final existing = customCardById(cardId);
      if (existing == null) return false;
      final updatedCard = existing.copyWith(design: design.copy());
      return updateCustomCard(updatedCard);
    } catch (_) {
      return false;
    }
  }

  BusinessCardDesign? printDesignForCard(String? cardId) {
    final id = cardId ?? _activeCardId;
    if (id == UserCustomCard.primaryId) return _profile.cardPrintDesign;
    return customCardById(id)?.design;
  }

  UserCustomCard? customCardById(String? cardId) {
    if (cardId == null || cardId.isEmpty || cardId == UserCustomCard.primaryId) {
      return null;
    }
    for (final card in _profile.customCards) {
      if (card.id == cardId) return card;
    }
    return null;
  }

  List<SocialLink> linksForCard(String? cardId) {
    final activeLinks =
        _profile.socialLinks.where((link) => link.isActive).toList();
    if (cardId == null ||
        cardId.isEmpty ||
        cardId == UserCustomCard.primaryId) {
      return activeLinks;
    }
    final card = customCardById(cardId);
    if (card == null || card.enabledLinkIds.isEmpty) {
      return activeLinks;
    }
    final enabled = card.enabledLinkIds.toSet();
    return activeLinks
        .where((l) => enabled.contains(l.id))
        .map(card.filterLinkEntries)
        .where((l) {
          if (l.hasMultipleEntries) return l.effectiveEntries.isNotEmpty;
          return l.value.trim().isNotEmpty || l.effectiveEntries.isNotEmpty;
        })
        .toList();
  }

  /// Mark Business/Pro locally so upgrade gates clear immediately after payment.
  /// Prefer following with [fetchProfile] to sync dates/plan from the API.
  void upgradeToPro() {
    _isProUser = true;
    _profile = _profile.copyWith(isPro: true);
    notifyListeners();
    final userId = _profile.id;
    if (userId != null && userId.isNotEmpty) {
      // Keep local cache in sync so restart / restore does not revive free tier.
      final cached = SharedPrefHelper.getObject(_profileCacheKey(userId));
      if (cached is Map) {
        final map = Map<String, dynamic>.from(cached);
        if (map.containsKey('user') && map['user'] is Map) {
          final user = Map<String, dynamic>.from(map['user'] as Map);
          user['isPro'] = true;
          map['user'] = user;
          SharedPrefHelper.putObject(_profileCacheKey(userId), map);
        } else {
          map['isPro'] = true;
          SharedPrefHelper.putObject(_profileCacheKey(userId), map);
        }
      }
    }
  }

  void setTemplateIndex(int index) {
    if (index >= 0 && index < templates.length) {
      _selectedTemplateIndex = index;
      notifyListeners();
    }
  }

  Future<bool> saveCardTemplate(int index) async {
    if (index < 0 || index >= templates.length) return false;

    final templateId = templates[index].id;
    _selectedTemplateIndex = index;

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: {'cardTemplateId': templateId},
      );

      if (response.success) {
        _profile = _profile.copyWith(cardTemplateId: templateId);
        notifyListeners();
        return true;
      }
    } catch (_) {}

    notifyListeners();
    return false;
  }

  /// Lightweight profile patch (no loading dialog) for setup progress / businessType.
  Future<ApiResponse> patchProfileFields(Map<String, dynamic> fields) async {
    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(jsonBody: fields);
      if (response.success && response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final profileData = data['user'] is Map<String, dynamic>
            ? data['user'] as Map<String, dynamic>
            : data;
        try {
          _profile = UserProfile.fromApiJson(profileData);
          _isProUser = _profile.isPro;
          notifyListeners();
        } catch (_) {}
      }
      return response;
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: e.toString(),
      );
    }
  }

  Future<ApiResponse> updateProfile({
    required String name,
    required String designation,
    required String company,
    required String bio,
    required String phone,
    required String email,
    required String website,
    String? country,
    String? currency,
    String? businessName,
    String? businessCategory,
    String? businessConcern,
    String? businessType,
    required List<SocialLink> links,
    Uint8List? profileImageBytes,
    Uint8List? coverImageBytes,
    required BuildContext context,
  }) async {
    _isLoading = true;
    notifyListeners();
    CustomDialog.loadingDialog(context);

    final resolvedCurrency = country != null
        ? resolveCurrency(country: country)
        : _profile.currency;

    // Profile name is the canonical display name. When businessName isn't
    // explicitly edited here, keep it in lockstep so cards/share don't keep
    // an old brand label (e.g. leftover "Zain").
    final trimmedName = name.trim();
    final explicitBiz = businessName?.trim();
    final syncedBusinessName =
        (explicitBiz != null && explicitBiz.isNotEmpty)
            ? explicitBiz
            : trimmedName;

    final updatedProfile = _profile.copyWith(
      name: trimmedName,
      designation: designation,
      company: company,
      bio: bio,
      phone: phone,
      email: email,
      website: website,
      socialLinks: links,
      country: country,
      currency: resolvedCurrency,
      businessName: syncedBusinessName,
      businessCategory: businessCategory,
      businessConcern: businessConcern,
      businessType: businessType,
    );

    final json = updatedProfile.toApiJson();
    json['businessName'] = syncedBusinessName;
    if (profileImageBytes != null && profileImageBytes.isNotEmpty) {
      json['profilePhoto'] = await bytesToBase64(profileImageBytes);
    }
    if (coverImageBytes != null && coverImageBytes.isNotEmpty) {
      log('Converting cover image to base64');
      json['coverPhoto'] = await bytesToBase64(coverImageBytes);
    }

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(jsonBody: json);

      if (response.success) {
        Map<String, dynamic>? cachedUser;
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final profileData = data['user'] is Map<String, dynamic>
              ? data['user'] as Map<String, dynamic>
              : data;
          cachedUser = Map<String, dynamic>.from(profileData);
          try {
            _profile = UserProfile.fromApiJson(profileData);
          } catch (_) {
            _profile = updatedProfile;
          }
        } else {
          _profile = updatedProfile;
        }
        // Ensure local + cache never keep a stale businessName after rename.
        if ((_profile.businessName ?? '').trim().isEmpty ||
            explicitBiz == null ||
            explicitBiz.isEmpty) {
          _profile = _profile.copyWith(businessName: trimmedName);
          cachedUser ??= <String, dynamic>{};
          cachedUser['businessName'] = trimmedName;
          cachedUser['name'] = trimmedName;
          if (_profile.id != null) {
            cachedUser['_id'] = _profile.id;
            cachedUser['id'] = _profile.id;
          }
        }
        if (cachedUser != null) {
          await _saveProfileCache(cachedUser);
        }
        await AccountStorage.updateActiveProfileMeta(
          userId: _profile.id,
          name: _profile.name,
          email: _profile.email,
          phone: _profile.phone,
          username: _profile.username,
          profilePhoto: _profile.profilePhotoUrl,
        );
        notifyListeners();
      }
      Navigator.pop(context);
      profileScore();
      return response;
    } catch (error) {
      Navigator.pop(context);
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: error.toString(),
        data: null,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> updateProfileVisibility({
    required bool isPublic,
    required BuildContext context,
  }) async {
    final previous = _profile.isPublic;
    _profile = _profile.copyWith(isPublic: isPublic);
    notifyListeners();

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: {'isPublic': isPublic},
      );

      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final profileData = data['user'] is Map<String, dynamic>
              ? data['user'] as Map<String, dynamic>
              : data;
          try {
            _profile = UserProfile.fromApiJson(profileData);
          } catch (_) {
            _profile = _profile.copyWith(isPublic: isPublic);
          }
        }
        notifyListeners();
      } else {
        _profile = _profile.copyWith(isPublic: previous);
        notifyListeners();
      }
      return response;
    } catch (error) {
      _profile = _profile.copyWith(isPublic: previous);
      notifyListeners();
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: error.toString(),
        data: null,
      );
    }
  }

  Future<ApiResponse> updateBusinessProfile({
    required String businessName,
    required String businessCategory,
    required double? latitude,
    required double? longitude,
    required String businessAddress,
    required String city,
    required String area,
    String? businessType,
    required BuildContext context,
  }) async {
    _isLoading = true;
    notifyListeners();
    CustomDialog.loadingDialog(context);

    final resolvedType = resolvePersistedBusinessType(
      businessType: businessType ?? _profile.businessType,
      businessCategory: businessCategory,
    );
    final updated = _profile.copyWith(
      businessName: businessName,
      businessCategory: businessCategory,
      businessType: resolvedType,
      latitude: latitude,
      longitude: longitude,
      businessAddress: businessAddress,
      city: city,
      area: area,
    );

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: {
          'businessName': businessName,
          'businessCategory': businessCategory,
          'businessType': resolvedType,
          'latitude': latitude,
          'longitude': longitude,
          'businessAddress': businessAddress,
          'city': city,
          'area': area,
        },
      );

      if (response.success) {
        Map<String, dynamic>? cachedUser;
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final profileData = data['user'] is Map<String, dynamic>
              ? data['user'] as Map<String, dynamic>
              : data;
          cachedUser = Map<String, dynamic>.from(profileData);
          try {
            _profile = UserProfile.fromApiJson(profileData);
          } catch (_) {
            _profile = updated;
          }
        } else {
          _profile = updated;
        }
        if (cachedUser != null) {
          await _saveProfileCache(cachedUser);
        }
        notifyListeners();
      }
      Navigator.pop(context);
      return response;
    } catch (error) {
      Navigator.pop(context);
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: error.toString(),
        data: null,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse> updateUsername({
    required String username,
    required BuildContext context,
  }) async {
    _isLoading = true;
    notifyListeners();
    CustomDialog.loadingDialog(context);

    final cleaned = username.trim().toLowerCase();
    final updatedProfile = _profile.copyWith(username: cleaned);

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: {'username': cleaned},
      );

      if (response.success) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final profileData = data['user'] is Map<String, dynamic>
              ? data['user'] as Map<String, dynamic>
              : data;
          try {
            _profile = UserProfile.fromApiJson(profileData);
          } catch (_) {
            _profile = updatedProfile;
          }
        } else {
          _profile = updatedProfile;
        }
        notifyListeners();
      }
      Navigator.pop(context);
      return response;
    } catch (error) {
      Navigator.pop(context);
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: error.toString(),
        data: null,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Keep local link payloads (incl. entries) and adopt remote Mongo ids / CDN logos.
  List<SocialLink> _syncLinksPreferLocal({
    required List<SocialLink> localLinks,
    required List<SocialLink> remoteLinks,
  }) {
    bool compatible(SocialLink a, SocialLink b) {
      // Never pair a website tile with catalog inventory (same template/label).
      if (a.isBusinessWebsiteLink != b.isBusinessWebsiteLink) return false;
      if (a.isCatalogLink != b.isCatalogLink) return false;
      if (a.isGalleryLink != b.isGalleryLink) return false;
      if (a.isDocumentLink != b.isDocumentLink) return false;
      return true;
    }

    SocialLink? matchRemote(SocialLink local) {
      for (final remote in remoteLinks) {
        if (remote.id == local.id && compatible(local, remote)) return remote;
      }
      for (final remote in remoteLinks) {
        if (!compatible(local, remote)) continue;
        if (local.templateId != null &&
            local.templateId!.isNotEmpty &&
            local.templateId == remote.templateId) {
          return remote;
        }
      }
      for (final remote in remoteLinks) {
        if (!compatible(local, remote)) continue;
        if (local.platformName.trim().toLowerCase() ==
            remote.platformName.trim().toLowerCase()) {
          return remote;
        }
      }
      return null;
    }

    return localLinks.map((local) {
      final remote = matchRemote(local);
      if (remote == null) return local;

      final remoteLogo = remote.logoUrl;
      final localLogo = local.logoUrl;
      final preferRemoteLogo = remoteLogo != null &&
          remoteLogo.startsWith('http') &&
          (localLogo == null ||
              localLogo.isEmpty ||
              !localLogo.startsWith('http'));

      // Prefer remote entries only when they actually contain multi/named data.
      final remoteEntries = remote.entries;
      final localEntries = local.entries;
      final remoteUseful = remoteEntries != null &&
          (remoteEntries.length > 1 ||
              remoteEntries.any((e) => e.name.trim().isNotEmpty));
      final entries = remoteUseful ? remoteEntries : localEntries;

      final localItems = local.catalogItems;
      final remoteItems = remote.catalogItems;
      final catalogItems = _mergeCatalogItemsPreferRicher(
        localItems,
        remoteItems,
      );
      final catalogCategories =
          (local.catalogCategories != null &&
                  local.catalogCategories!.isNotEmpty)
              ? local.catalogCategories
              : remote.catalogCategories;
      // Prefer remote modifier library so Mongo-assigned group _ids stick.
      final catalogModifierGroups =
          (remote.catalogModifierGroups != null &&
                  remote.catalogModifierGroups!.isNotEmpty)
              ? remote.catalogModifierGroups
              : local.catalogModifierGroups;

      return local.copyWith(
        id: RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(remote.id)
            ? remote.id
            : local.id,
        logoUrl: preferRemoteLogo ? remoteLogo : localLogo,
        entries: entries,
        catalogItems: catalogItems,
        catalogCategories: catalogCategories,
        catalogModifierGroups: catalogModifierGroups,
        actionType: (local.actionType != null && local.actionType!.isNotEmpty)
            ? local.actionType
            : remote.actionType,
        fieldType: (local.fieldType != null && local.fieldType!.isNotEmpty)
            ? local.fieldType
            : remote.fieldType,
        catalogType: (local.catalogType != null &&
                local.catalogType!.trim().isNotEmpty)
            ? local.catalogType
            : remote.catalogType,
        value: (entries != null && entries.isNotEmpty)
            ? entries.first.value
            : local.value,
      );
    }).toList();
  }

  /// Keep local edits, but never drop sizes/prices that only exist remotely
  /// (or vice versa when local still has richer size data).
  static List<CatalogItem>? _mergeCatalogItemsPreferRicher(
    List<CatalogItem>? local,
    List<CatalogItem>? remote,
  ) {
    if (local == null || local.isEmpty) return remote;
    if (remote == null || remote.isEmpty) return local;

    final remoteById = <String, CatalogItem>{
      for (final r in remote)
        if (r.id.trim().isNotEmpty) r.id.trim(): r,
    };
    final remoteByName = <String, CatalogItem>{
      for (final r in remote)
        if (r.name.trim().isNotEmpty) r.name.trim().toLowerCase(): r,
    };

    CatalogItem mergeOne(CatalogItem l) {
      final r = (l.id.trim().isNotEmpty ? remoteById[l.id.trim()] : null) ??
          remoteByName[l.name.trim().toLowerCase()];
      if (r == null) return l;

      final localSizes =
          l.variants.where((v) => v.name.trim().isNotEmpty).toList();
      final remoteSizes =
          r.variants.where((v) => v.name.trim().isNotEmpty).toList();
      final localHasPricedSize = localSizes.any((v) => v.price > 0);
      final remoteHasPricedSize = remoteSizes.any((v) => v.price > 0);

      var variants = l.variants;
      if (localSizes.isEmpty && remoteSizes.isNotEmpty) {
        variants = r.variants;
      } else if (localSizes.isNotEmpty &&
          remoteSizes.isNotEmpty &&
          !localHasPricedSize &&
          remoteHasPricedSize) {
        variants = r.variants;
      } else if (localSizes.isNotEmpty && remoteSizes.isNotEmpty) {
        // Prefer remote Mongo ids while keeping local prices when set.
        variants = remoteHasPricedSize && !localHasPricedSize
            ? r.variants
            : (localHasPricedSize ? l.variants : r.variants);
      }

      final price = l.price > 0
          ? l.price
          : (r.price > 0
              ? r.price
              : (variants.isNotEmpty
                  ? variants
                      .map((v) => v.price)
                      .where((p) => p > 0)
                      .fold<double>(0, (a, b) => a == 0 || b < a ? b : a)
                  : 0));

      return l.copyWith(
        id: r.id.isNotEmpty ? r.id : l.id,
        price: price.toDouble(),
        variants: variants,
        optionGroupIds: l.optionGroupIds.isNotEmpty
            ? l.optionGroupIds
            : r.optionGroupIds,
        optionGroups:
            l.optionGroups.isNotEmpty ? l.optionGroups : r.optionGroups,
      );
    }

    return local.map(mergeOne).toList();
  }

  String _linkEntriesCacheKey([UserProfile? profile]) {
    final p = profile ?? _profile;
    if (p.id != null && p.id!.trim().isNotEmpty) return p.id!.trim();
    if (p.username != null && p.username!.trim().isNotEmpty) {
      return 'user:${p.username!.trim()}';
    }
    return 'local_profile';
  }

  Future<ApiResponse> updateLinks({
    required List<SocialLink> links,
    required BuildContext context,
  }) async {
    _isLoading = true;
    notifyListeners();
    CustomDialog.loadingDialog(context);

    // Always treat the just-edited list as source of truth (keeps entries).
    final savedLinks = List<SocialLink>.from(links);

    try {
      final repo = AuthRepo();
      final response = await repo.updateProfile(
        jsonBody: savedLinks.isEmpty
            ? {"links": []}
            : {"links": savedLinks.map((link) => link.toApiJson()).toList()},
      );

      if (response.success) {
        var nextLinks = savedLinks;
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          final profileData = data['user'] is Map<String, dynamic>
              ? data['user'] as Map<String, dynamic>
              : data;
          try {
            final remote = UserProfile.fromApiJson(profileData);
            nextLinks = _syncLinksPreferLocal(
              localLinks: savedLinks,
              remoteLinks: remote.socialLinks,
            );
            _profile = remote.copyWith(
              id: (remote.id != null && remote.id!.isNotEmpty)
                  ? remote.id
                  : _profile.id,
              socialLinks: nextLinks,
            );
          } catch (_) {
            _profile = _profile.copyWith(socialLinks: nextLinks);
          }
        } else {
          _profile = _profile.copyWith(socialLinks: nextLinks);
        }

        final cacheKey = _linkEntriesCacheKey();
        await LinkEntriesCache.save(cacheKey, nextLinks);
        nextLinks = await LinkEntriesCache.apply(cacheKey, nextLinks);
        // Re-apply saved entries in case cache key was empty on an older build.
        nextLinks = _syncLinksPreferLocal(
          localLinks: savedLinks,
          remoteLinks: nextLinks,
        );
        _profile = _profile.copyWith(socialLinks: nextLinks);
        await LinkEntriesCache.save(_linkEntriesCacheKey(), nextLinks);

        notifyListeners();
        profileScore();
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      } else if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      return response;
    } catch (error) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      return ApiResponse<dynamic>(
        success: false,
        statusCode: 0,
        message: error.toString(),
        data: null,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  addSocialLink(
    SocialPlatform platform,
    String value,
    bool showLink,
    context,
  ) async {
    final newLink = SocialLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: platform,
      value: value,
      isActive: true,
      isPublic: showLink,
    );
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks)
      ..add(newLink);
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    await profileProvider.updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  addTemplateLink(
    LinkTemplate template,
    String value,
    bool showLink,
    context, {
    List<LinkEntry>? entries,
  }) async {
    final primaryValue =
        (entries != null && entries.isNotEmpty) ? entries.first.value : value;
    // Keep brand/template logo on the link; entry photos stay on entries only.
    final newLink = SocialLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: SocialPlatform.wave,
      templateId: template.id,
      customLabel: template.label,
      fieldLabel: template.fieldLabel,
      fieldType: template.fieldType,
      actionType: template.actionType,
      logoUrl: template.logo,
      value: primaryValue,
      entries: entries,
      isActive: true,
      isPublic: showLink,
    );
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks)
      ..add(newLink);
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    await profileProvider.updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  Future<void> addGalleryLink({
    required LinkTemplate template,
    required BuildContext context,
  }) async {
    final alreadyHas = _profile.socialLinks.any((link) => link.isGalleryLink);
    if (alreadyHas) return;

    final newLink = SocialLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: SocialPlatform.wave,
      templateId: template.id.isNotEmpty ? template.id : null,
      customLabel: template.label.isNotEmpty ? template.label : 'Gallery',
      fieldLabel: template.fieldLabel,
      fieldType: 'gallery',
      actionType: 'gallery',
      logoUrl: template.logo,
      url: 'gallery:',
      value: 'gallery',
      isCustom: true,
      isActive: true,
      isPublic: true,
    );
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks)
      ..add(newLink);
    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  /// Ensures a profile link exists for the owner's business website.
  /// [isPublic] must track BusinessWebsite publish status (draft/unpublished = false).
  Future<void> addBusinessWebsiteLink({
    LinkTemplate? template,
    required String publicUrl,
    required BuildContext context,
    String websiteType = 'menu',
    String? catalogType,
    bool isPublic = true,
  }) async {
    final url = publicUrl.trim();
    if (url.isEmpty) return;

    final resolvedCatalogType = catalogType ??
        (websiteType == 'service'
            ? 'services'
            : websiteType == 'products'
                ? 'products'
                : websiteType == 'portfolio'
                    ? 'portfolio'
                    : 'menu');

    final label = template?.label.isNotEmpty == true
        ? template!.label
        : (websiteType == 'service'
            ? 'Services'
            : websiteType == 'products'
                ? (_profile.businessType == 'stay' ? 'Rooms' : 'Products')
                : websiteType == 'portfolio'
                    ? 'Portfolio'
                    : 'Menu');

    // One public website link per websiteType (menu/catalog/empty treated same).
    final matchingIndexes = <int>[];
    for (var i = 0; i < _profile.socialLinks.length; i++) {
      final link = _profile.socialLinks[i];
      if (!link.isBusinessWebsiteLink) continue;
      if (catalogTypesMatch(link.catalogType, resolvedCatalogType)) {
        matchingIndexes.add(i);
      }
    }

    if (matchingIndexes.isNotEmpty) {
      final existingIndex = matchingIndexes.first;
      final existing = _profile.socialLinks[existingIndex];
      final updatedLinks = List<SocialLink>.from(_profile.socialLinks);
      updatedLinks[existingIndex] = existing.copyWith(
        url: url,
        value: url,
        actionType: 'business_website',
        fieldType: 'business_website',
        catalogType: resolvedCatalogType,
        customLabel: existing.customLabel?.isNotEmpty == true
            ? existing.customLabel
            : label,
        logoUrl: existing.logoUrl?.isNotEmpty == true
            ? existing.logoUrl
            : template?.logo,
        templateId: existing.templateId ??
            (template != null && template.id.isNotEmpty ? template.id : null),
        isPublic: isPublic,
        isActive: true,
      );
      // Drop accidental duplicate website tiles of the same type.
      for (final idx in matchingIndexes.skip(1).toList().reversed) {
        updatedLinks.removeAt(idx);
      }
      await updateLinks(links: updatedLinks, context: context);
      notifyListeners();
      return;
    }

    final newLink = SocialLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: SocialPlatform.wave,
      templateId: template != null && template.id.isNotEmpty
          ? template.id
          : null,
      customLabel: label,
      fieldLabel: template?.fieldLabel,
      fieldType: 'business_website',
      actionType: 'business_website',
      catalogType: resolvedCatalogType,
      logoUrl: template?.logo,
      url: url,
      value: url,
      isCustom: true,
      isActive: true,
      isPublic: isPublic,
    );
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks)
      ..add(newLink);
    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  /// Removes profile business_website tile(s) for a typed website.
  /// Catalog inventory links are kept.
  Future<void> removeBusinessWebsiteLink({
    required BuildContext context,
    String websiteType = 'menu',
    String? catalogType,
  }) async {
    final resolvedCatalogType = catalogType ??
        (websiteType == 'service'
            ? 'services'
            : websiteType == 'products'
                ? 'products'
                : websiteType == 'portfolio'
                    ? 'portfolio'
                    : 'menu');

    final updatedLinks = _profile.socialLinks
        .where(
          (link) =>
              !(link.isBusinessWebsiteLink &&
                  catalogTypesMatch(link.catalogType, resolvedCatalogType)),
        )
        .toList();
    if (updatedLinks.length == _profile.socialLinks.length) return;
    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  addCustomTemplateLink({
    required LinkTemplate template,
    required String label,
    required String value,
    required bool showLink,
    required BuildContext context,
    String logo = '',
    Map<String, String>? bankDetails,
    Map<String, String>? contactCard,
    List<LinkEntry>? entries,
  }) async {
    final primaryValue =
        (entries != null && entries.isNotEmpty) ? entries.first.value : value;
    final entryLogo = (entries != null &&
            entries.isNotEmpty &&
            (entries.first.logo?.isNotEmpty ?? false))
        ? entries.first.logo!
        : '';
    final newLink = SocialLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      platform: contactCard != null
          ? SocialPlatform.contact
          : SocialPlatform.wave,
      templateId: template.id,
      customLabel: label,
      fieldLabel: template.fieldLabel,
      fieldType: template.fieldType,
      actionType: template.actionType,
      logoUrl: logo.isNotEmpty
          ? logo
          : (entryLogo.isNotEmpty ? entryLogo : template.logo),
      value: primaryValue,
      bankDetails: bankDetails,
      contactCard: contactCard,
      entries: entries,
      isCustom: true,
      isActive: true,
      isPublic: showLink,
    );
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks)
      ..add(newLink);
    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  updateSocialLink(
    SocialPlatform platform,
    String value,
    bool showLink,
    context,
  ) async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    final existingIndex = _profile.socialLinks.indexWhere(
      (link) => link.platform == platform,
    );

    List<SocialLink> updatedLinks = List<SocialLink>.from(_profile.socialLinks);

    if (existingIndex != -1) {
      // 🔁 Update existing link
      updatedLinks[existingIndex] = SocialLink(
        id: updatedLinks[existingIndex].id,
        platform: platform,
        value: value,
        isActive: true,
        isPublic: showLink,
      );
    } else {
      // ➕ Add new link
      updatedLinks.add(
        SocialLink(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          platform: platform,
          value: value,
          isActive: true,
          isPublic: showLink,
        ),
      );
    }

    await profileProvider.updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  updateTemplateLink(
    SocialLink link,
    String value,
    bool showLink,
    context, {
    List<LinkEntry>? entries,
  }) async {
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks);
    final existingIndex = updatedLinks.indexWhere((item) => item.id == link.id);

    if (existingIndex != -1) {
      final primaryValue =
          (entries != null && entries.isNotEmpty) ? entries.first.value : value;
      // Do not promote entry photos onto logoUrl — profile keeps brand icon.
      updatedLinks[existingIndex] = link.copyWith(
        value: primaryValue,
        logoUrl: link.logoUrl,
        entries: entries ?? link.entries,
        url: '',
        isActive: true,
        isPublic: showLink,
      );
    } else if (entries != null && entries.isNotEmpty) {
      // ID mismatch after sync — match by templateId / label and still save.
      final fallbackIndex = updatedLinks.indexWhere(
        (item) =>
            (link.templateId != null &&
                link.templateId!.isNotEmpty &&
                item.templateId == link.templateId) ||
            item.platformName.toLowerCase() == link.platformName.toLowerCase(),
      );
      if (fallbackIndex != -1) {
        updatedLinks[fallbackIndex] = updatedLinks[fallbackIndex].copyWith(
          value: entries.first.value,
          entries: entries,
          url: '',
          isActive: true,
          isPublic: showLink,
        );
      }
    }

    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  updateCustomTemplateLink({
    required SocialLink link,
    required String label,
    required String value,
    required bool showLink,
    required BuildContext context,
    String? logo,
    Map<String, String>? bankDetails,
    Map<String, String>? contactCard,
    List<LinkEntry>? entries,
  }) async {
    final updatedLinks = List<SocialLink>.from(_profile.socialLinks);
    final existingIndex = updatedLinks.indexWhere((item) => item.id == link.id);

    if (existingIndex != -1) {
      final primaryValue =
          (entries != null && entries.isNotEmpty) ? entries.first.value : value;
      updatedLinks[existingIndex] = link.copyWith(
        platform: contactCard != null ? SocialPlatform.contact : null,
        customLabel: label,
        value: primaryValue,
        logoUrl: logo?.isNotEmpty == true ? logo : link.logoUrl,
        bankDetails: bankDetails,
        contactCard: contactCard,
        entries: entries ?? link.entries,
        actionType: contactCard != null
            ? 'contact_card'
            : link.actionType,
        isCustom: true,
        isActive: true,
        isPublic: showLink,
      );
    }

    await updateLinks(links: updatedLinks, context: context);
    notifyListeners();
  }

  // void updateSocialLink(String id, String newValue, bool isActive) {
  //   final updatedLinks = _profile.socialLinks.map((link) {
  //     if (link.id == id) {
  //       return link.copyWith(value: newValue, isActive: isActive);
  //     }
  //     return link;
  //   }).toList();
  //   _profile = _profile.copyWith(socialLinks: updatedLinks);
  //   notifyListeners();
  // }

  Future<void> deleteSocialLink(String id, BuildContext context) async {
    final updatedLinks = _profile.socialLinks
        .where((link) => link.id != id)
        .toList();
    await updateLinks(links: updatedLinks, context: context);
    profileScore();
    notifyListeners();
  }

  void toggleLinkActive(String id) {
    final updatedLinks = _profile.socialLinks.map((link) {
      if (link.id == id) {
        return link.copyWith(isActive: !link.isActive);
      }
      return link;
    }).toList();
    _profile = _profile.copyWith(socialLinks: updatedLinks);
    notifyListeners();
  }

  int _reorderSaveToken = 0;

  /// Reorders active profile links. [oldIndex] / [newIndex] refer to the
  /// visible (active) list. Inactive links keep their relative order after.
  void reorderSocialLinks(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;

    final active = _profile.socialLinks.where((l) => l.isActive).toList();
    final inactive = _profile.socialLinks.where((l) => !l.isActive).toList();
    if (oldIndex < 0 || oldIndex >= active.length) return;
    if (newIndex < 0 || newIndex >= active.length) return;

    final item = active.removeAt(oldIndex);
    newIndex = newIndex.clamp(0, active.length);
    active.insert(newIndex, item);

    _profile = _profile.copyWith(socialLinks: [...active, ...inactive]);
    notifyListeners();

    final token = ++_reorderSaveToken;
    Future.delayed(const Duration(milliseconds: 400), () {
      if (token != _reorderSaveToken) return;
      _persistLinkOrder();
    });
  }

  Future<void> _persistLinkOrder() async {
    try {
      final repo = AuthRepo();
      await repo.updateProfile(
        jsonBody: {
          'links': _profile.socialLinks.map((link) => link.toApiJson()).toList(),
        },
      );
    } catch (_) {}
  }

  List<GalleryItem> _galleryFromResponse(dynamic data) {
    if (data is Map) {
      return GalleryItem.listFrom(data['gallery']);
    }
    return GalleryItem.listFrom(data);
  }

  Future<ApiResponse> addGalleryPhotos(List<Uint8List> images) async {
    if (images.isEmpty) {
      return ApiResponse(success: false, statusCode: 0, message: 'No photos selected');
    }

    final remaining = galleryMaxItems - _profile.gallery.length;
    if (remaining <= 0) {
      return ApiResponse(
        success: false,
        statusCode: 400,
        message: 'Gallery can have up to $galleryMaxItems photos',
      );
    }

    _isGalleryUploading = true;
    notifyListeners();

    var added = 0;
    String? lastError;
    final toUpload = images.take(remaining).toList();

    try {
      final repo = AuthRepo();
      for (final bytes in toUpload) {
        final image = await bytesToCompressedDataUri(bytes);
        final res = await repo.addGalleryItem(image: image);
        if (res.success) {
          added++;
          final gallery = _galleryFromResponse(res.data);
          if (gallery.isNotEmpty) {
            _profile = _profile.copyWith(gallery: gallery);
          }
        } else {
          lastError = res.message;
        }
      }
      profileScore();
    } finally {
      _isGalleryUploading = false;
      notifyListeners();
    }

    if (added == 0) {
      return ApiResponse(
        success: false,
        statusCode: 400,
        message: lastError ?? 'Could not add photos',
      );
    }

    return ApiResponse(
      success: true,
      statusCode: 201,
      message: added == 1 ? 'Photo added' : '$added photos added',
      data: {'added': added},
    );
  }

  Future<ApiResponse> deleteGalleryItem(String itemId) async {
    if (itemId.isEmpty) {
      return ApiResponse(success: false, statusCode: 0, message: 'Photo not found');
    }

    final res = await AuthRepo().deleteGalleryItem(itemId: itemId);
    if (res.success) {
      final gallery = _galleryFromResponse(res.data);
      final hasGalleryKey =
          res.data is Map && (res.data as Map).containsKey('gallery');
      _profile = _profile.copyWith(
        gallery: hasGalleryKey
            ? gallery
            : _profile.gallery.where((item) => item.id != itemId).toList(),
      );
      profileScore();
      notifyListeners();
    }
    return res;
  }

  void incrementViews() {
    _profile = _profile.copyWith(viewsCount: _profile.viewsCount + 1);
    notifyListeners();
  }

  void incrementScans() {
    _profile = _profile.copyWith(scansCount: _profile.scansCount + 1);
    notifyListeners();
  }

  double score = 0;

  static const _scoreItemWeight = 100 / 7;

  void profileScore() {
    double newScore = 0;
    if (profile.name.isNotEmpty) newScore += _scoreItemWeight;
    if (profile.bio.isNotEmpty) newScore += _scoreItemWeight;
    if (profile.profilePhotoUrl?.isNotEmpty ?? false) newScore += _scoreItemWeight;
    if (profile.coverPhotoUrl?.isNotEmpty ?? false) newScore += _scoreItemWeight;
    if (profile.socialLinks.length >= 3) newScore += _scoreItemWeight;
    if (profile.gallery.isNotEmpty) newScore += _scoreItemWeight;
    if (profile.isPro == true) newScore += _scoreItemWeight;
    score = newScore.clamp(0, 100);
    notifyListeners();
  }
}
