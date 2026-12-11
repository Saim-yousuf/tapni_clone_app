import 'package:flutter/material.dart';
import 'package:tapni_app/models/lead.dart';
import 'package:tapni_app/models/contact_category.dart';
import 'package:tapni_app/models/activity.dart';
import 'package:tapni_app/repository/auth_repo.dart';

class LeadsProvider extends ChangeNotifier {
  final AuthRepo _authRepo = AuthRepo();


  List<Lead> _leads = [];
  List<ContactCategory> _categories = [];
  bool _isLoading = false;
  bool _hasLoadedLeads = false;
  String _searchQuery = '';
  String? _activeCategoryId; // null means 'All'

  // Filter States
  String _activeSource = 'All';
  String _sortBy = 'Creation Date';
  String _sortOrder = 'Descending';
  DateTime? _startDate;
  DateTime? _endDate;
  List<String> _activeMarkers = [];

  // ── Activities (local mock state) ───────────────────────────────────────────
  final List<Activity> _activities = [];

  // ── Filtered leads ──────────────────────────────────────────────────────────
  List<Lead> get allLeads => List.unmodifiable(_leads);

  List<Lead> get leads {
    List<Lead> filtered = _leads;

    // Filter by Source
    if (_activeSource != 'All') {
      if (_activeSource == 'Manually') {
        filtered = filtered.where((l) => l.contactUser == null).toList();
      } else if (_activeSource == 'Scan') {
        filtered = filtered.where((l) => l.contactUser != null).toList();
      } else {
        filtered = []; // Direct, Form
      }
    }

    // Filter by Date Range
    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((l) {
        return l.timestamp.isAfter(_startDate!.subtract(const Duration(days: 1))) &&
               l.timestamp.isBefore(_endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    // Filter by Category/Markers
    if (_activeMarkers.isNotEmpty) {
      filtered = filtered.where((l) => l.category != null && _activeMarkers.contains(l.category!.id)).toList();
    } else if (_activeCategoryId != null) {
      filtered = filtered.where((l) => l.category?.id == _activeCategoryId).toList();
    }

    // Filter by Search Query
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (l) =>
                l.displayName.toLowerCase().contains(q) ||
                l.displayEmail.toLowerCase().contains(q) ||
                l.displayPhone.toLowerCase().contains(q) ||
                l.displayCompany.toLowerCase().contains(q),
          )
          .toList();
    }

    // Sorting
    filtered.sort((a, b) {
      int cmp = 0;
      if (_sortBy == 'Full Name') {
        cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      } else {
        cmp = a.timestamp.compareTo(b.timestamp);
      }
      return _sortOrder == 'Descending' ? -cmp : cmp;
    });

    return filtered;
  }

  List<ContactCategory> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  bool get hasLoadedLeads => _hasLoadedLeads;
  String? get activeCategoryId => _activeCategoryId;

  // Filter Getters
  String get activeSource => _activeSource;
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  List<String> get activeMarkers => _activeMarkers;

  // ── Activities getter ────────────────────────────────────────────────────────
  List<Activity> get activities => _activities;

  LeadsProvider() {
    fetchCategories();
    fetchLeads();
  }

  // ── Search / Filter ──────────────────────────────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setActiveCategory(String? categoryId) {
    _activeCategoryId = categoryId;
    _activeMarkers = categoryId == null ? [] : [categoryId];
    notifyListeners();
  }

  void applyFilters({
    required String source,
    required String sortBy,
    required String sortOrder,
    DateTime? startDate,
    DateTime? endDate,
    required List<String> activeMarkers,
  }) {
    _activeSource = source;
    _sortBy = sortBy;
    _sortOrder = sortOrder;
    _startDate = startDate;
    _endDate = endDate;
    _activeMarkers = activeMarkers;
    
    // Sync with chip active category if exactly one marker is selected
    if (activeMarkers.length == 1) {
      _activeCategoryId = activeMarkers.first;
    } else if (activeMarkers.isEmpty) {
      _activeCategoryId = null;
    }

    notifyListeners();
  }

  void resetFilters() {
    _activeSource = 'All';
    _sortBy = 'Creation Date';
    _sortOrder = 'Descending';
    _startDate = null;
    _endDate = null;
    _activeMarkers = [];
    _activeCategoryId = null;
    notifyListeners();
  }

  // ── Fetch Categories ─────────────────────────────────────────────────────────
  Future<void> fetchCategories() async {
    try {
      final res = await _authRepo.getContactCategories();
      if (res.success && res.data is Map) {
        final map = _asStringMap(res.data);
        final raw = map?['categories'] ?? map?['data'] ?? [];
        final List data = raw is List ? raw : [];
        _categories = data
            .map(_categoryFromJson)
            .whereType<ContactCategory>()
            .toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    }
  }

  // ── Fetch Leads ──────────────────────────────────────────────────────────────
  Future<void>? _fetchLeadsInFlight;

  /// [silent] keeps the current list on screen (no shimmer). Defaults to silent
  /// after the first successful/attempted load so tab revisits don't flash.
  Future<void> fetchLeads({bool? silent}) {
    final effectiveSilent = silent ?? _hasLoadedLeads;
    return _fetchLeadsInFlight ??=
        _fetchLeadsBody(silent: effectiveSilent).whenComplete(() {
      _fetchLeadsInFlight = null;
    });
  }

  Future<void> _fetchLeadsBody({required bool silent}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final res = await _authRepo.getContacts();
      if (res.success && res.data is Map) {
        final map = res.data as Map;
        final raw = map['contacts'] ?? map['data'] ?? map['leads'] ?? [];
        final List data = raw is List ? raw : [];
        _leads = data
            .whereType<Map>()
            .map((e) => Lead.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      debugPrint("Error fetching leads: $e");
    } finally {
      _hasLoadedLeads = true;
      if (_isLoading) _isLoading = false;
      notifyListeners();
    }
  }

  // ── Clear Data on Logout ───────────────────────────────────────────────────
  void clearData() {
    _leads.clear();
    _categories.clear();
    _activities.clear();
    _isLoading = false;
    _hasLoadedLeads = false;
    _activeSource = 'All';
    _sortBy = 'Creation Date';
    _sortOrder = 'Descending';
    _startDate = null;
    _endDate = null;
    _activeMarkers = [];
    _activeCategoryId = null;
    _searchQuery = '';
    notifyListeners();
  }

  // ── Add manual contact ───────────────────────────────────────────────────────
  Future<bool> addLead({
    required String name,
    required String email,
    required String phone,
    required String company,
    String jobTitle = '',
    String website = '',
    String note = '',
    String address = '',
  }) async {
    try {
      final res = await _authRepo.addManualContact(
        name: name,
        email: email,
        phone: phone,
        company: company,
        jobTitle: jobTitle,
        website: website,
        note: note,
        address: address,
      );
      if (res.success && res.data is Map) {
        final data = (res.data as Map)['contact'];
        if (data != null) {
          _leads.insert(0, Lead.fromJson(data));
          _addActivity(
            title: 'New Contact Added',
            description: 'You added $name to your contacts.',
            type: ActivityType.lead,
          );
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      debugPrint("Error adding lead: $e");
    }
    return false;
  }

  // ── Add scanned contact ──────────────────────────────────────────────────────
  Future<bool> addScannedContact(String username) async {
    try {
      final res = await _authRepo.addScannedContact(username: username);
      if (res.success && res.data is Map) {
        final data = (res.data as Map)['contact'];
        if (data != null) {
          final lead = Lead.fromJson(data);
          // Avoid duplicates
          if (!_leads.any((l) => l.id == lead.id)) {
            _leads.insert(0, lead);
            _addActivity(
              title: 'Contact Scanned',
              description: '${lead.name} was added via QR scan.',
              type: ActivityType.scan,
            );
            notifyListeners();
          }
          return true;
        }
        // "Already in contacts" still returns 200
        return true;
      }
    } catch (e) {
      debugPrint("Error adding scanned contact: $e");
    }
    return false;
  }

  // ── Update contact ───────────────────────────────────────────────────────────
  Future<bool> updateLead(String id, Map<String, dynamic> data) async {
    try {
      final res = await _authRepo.updateContact(id: id, data: data);
      if (res.success && res.data is Map) {
        final updatedData = (res.data as Map)['contact'];
        if (updatedData != null) {
          final index = _leads.indexWhere((l) => l.id == id);
          if (index != -1) {
            _leads[index] = Lead.fromJson(updatedData);
            notifyListeners();
            return true;
          }
        }
      }
    } catch (e) {
      debugPrint("Error updating lead: $e");
    }
    return false;
  }

  // ── Delete contact ───────────────────────────────────────────────────────────
  Future<bool> deleteLead(String id) async {
    final index = _leads.indexWhere((l) => l.id == id);
    final Lead? removed = index >= 0 ? _leads.removeAt(index) : null;
    if (removed != null) notifyListeners();

    try {
      final res = await _authRepo.deleteContact(id);
      if (res.success) return true;
    } catch (e) {
      debugPrint("Error deleting lead: $e");
    }

    // API failed — put the contact back.
    if (removed != null) {
      final insertAt = index.clamp(0, _leads.length);
      _leads.insert(insertAt, removed);
      notifyListeners();
    }
    return false;
  }

  // ── Create category ──────────────────────────────────────────────────────────
  Future<bool> createCategory(String name, String color) async {
    try {
      final res = await _authRepo.createContactCategory(
        name: name,
        color: color,
      );
      if (!res.success) return false;

      final created = _categoryFromResponse(res.data);
      if (created != null) {
        _categories = [
          created,
          ..._categories.where((c) => c.id != created.id),
        ];
        notifyListeners();
      }

      // Always refetch so chips update even if create response has no `category`.
      await fetchCategories();
      return true;
    } catch (e) {
      debugPrint("Error creating category: $e");
    }
    return false;
  }

  // ── Delete category ──────────────────────────────────────────────────────────
  Future<bool> deleteCategory(String id) async {
    try {
      final res = await _authRepo.deleteContactCategory(id);
      if (res.success) {
        _categories = _categories.where((c) => c.id != id).toList();

        // Clear category from leads locally
        for (int i = 0; i < _leads.length; i++) {
          if (_leads[i].category?.id == id) {
            _leads[i] = _leads[i].copyWith(category: null);
          }
        }

        if (_activeCategoryId == id) {
          _activeCategoryId = null;
        }

        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Error deleting category: $e");
    }
    return false;
  }

  // ── Activities management ────────────────────────────────────────────────────
  void _addActivity({
    required String title,
    required String description,
    required ActivityType type,
  }) {
    _activities.insert(
      0,
      Activity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        timestamp: DateTime.now(),
        type: type,
      ),
    );
    if (_activities.length > 20) {
      _activities.removeLast();
    }
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  ContactCategory? _categoryFromJson(dynamic value) {
    final map = _asStringMap(value);
    if (map == null) return null;
    final category = ContactCategory.fromJson(map);
    if (category.id.isEmpty && category.name.isEmpty) return null;
    return category;
  }

  ContactCategory? _categoryFromResponse(dynamic payload) {
    final map = _asStringMap(payload);
    if (map == null) return null;
    return _categoryFromJson(map['category']) ??
        _categoryFromJson(map['data']) ??
        _categoryFromJson(map);
  }
}