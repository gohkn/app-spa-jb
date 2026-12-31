import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/spa.dart';
import '../repositories/spa_repository.dart';
import '../utils/shortlist.dart';

enum SpaSortOption {
  topRated('Top Rated'),
  lowestPrice('Lowest Price'),
  mostReviewed('Most Reviewed'),
  alphabetical('Name (A–Z)');

  const SpaSortOption(this.label);
  final String label;
}

enum SpaCrossingFilter {
  all('All Routes'),
  causeway('Causeway Side'),
  tuas('Tuas Side');

  const SpaCrossingFilter(this.label);
  final String label;
}

enum SpaAccessFilter {
  all('All Access'),
  walkableCiq('Walkable CIQ'),
  mallParking('Mall / Parking'),
  couplesSuite('Couples Suite');

  const SpaAccessFilter(this.label);
  final String label;
}

enum SpaQuickGoal {
  deepMuscle('Deep Muscle'),
  footReflex('Foot Reflexology'),
  couples('Couples Suite'),
  lateNight('Late Night'),
  rainyMall('Rainy-Day Mall');

  const SpaQuickGoal(this.label);
  final String label;
}

class SpaDirectoryController extends ChangeNotifier {
  SpaDirectoryController({
    required this._repository,
    required this._preferences,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    final saved = _preferences.getStringList(_favoritesStorageKey) ?? const [];
    _favoriteIds.addAll(saved);
    final savedSort = _preferences.getString(_shortlistSortStorageKey);
    if (savedSort != null) {
      for (final option in ShortlistSort.values) {
        if (option.name == savedSort) {
          _shortlistSort = option;
          break;
        }
      }
    }
    _hasSeenWelcome = _preferences.getBool(_welcomeSeenStorageKey) ?? false;
    final savedVisited =
        _preferences.getStringList(_visitedStorageKey) ?? const [];
    _visitedIds.addAll(savedVisited);
    final savedViewed =
        _preferences.getStringList(_recentlyViewedStorageKey) ?? const [];
    _recentlyViewedIds.addAll(savedViewed.take(maxRecentlyViewed));
    _loadPersonalRatings();
    _loadSpaNotes();
    _loadCustomPhotos();
  }

  static const String _favoritesStorageKey = 'jb_spa_favorite_ids';
  static const String _shortlistSortStorageKey = 'jb_spa_shortlist_sort_v1';
  static const String _notesStorageKey = 'jb_spa_notes_v1';
  static const String _welcomeSeenStorageKey = 'jb_spa_welcome_seen_v1';
  static const String _visitedStorageKey = 'jb_spa_visited_ids_v1';
  static const String _personalRatingsStorageKey = 'jb_spa_personal_ratings_v1';
  static const String _recentlyViewedStorageKey =
      'jb_spa_recently_viewed_ids_v1';
  static const int maxRecentlyViewed = 6;
  static const String _customPhotoBytesStorageKey =
      'jb_spa_custom_photo_bytes_v1';
  static const String _customPhotoUrlsStorageKey =
      'jb_spa_custom_photo_urls_v1';
  static const int maxCustomPhotoBytes = 1500 * 1024;
  static const String allAreasLabel = 'All Areas';
  static const String allCategoriesLabel = 'All Styles';
  static const List<int> budgetCapOptions = [150, 220];

  static const List<String> preferredAreaOrder = [
    allAreasLabel,
    'Mount Austin',
    'JB City Centre',
    'Southkey & Pelangi',
    'Bukit Indah',
    'Skudai & Sutera',
    'Eco Botanic',
    'Taman Molek',
  ];

  final SpaRepository _repository;
  final SharedPreferences _preferences;
  final DateTime Function() _clock;

  List<Spa> _allSpas = const [];
  final Set<String> _favoriteIds = <String>{};
  final Set<String> _visitedIds = <String>{};
  final Map<String, int> _personalRatingsById = <String, int>{};
  final List<String> _recentlyViewedIds = <String>[];
  final Map<String, String> _sessionPhotoUrls = <String, String>{};
  final Set<String> _inFlightPhotoKeys = <String>{};
  final Map<String, Uint8List> _customPhotoBytesBySpa = <String, Uint8List>{};
  final Map<String, String> _customPhotoUrlsBySpa = <String, String>{};
  final Map<String, String> _spaNotesById = <String, String>{};

  bool _hasSeenWelcome = false;
  bool get hasSeenWelcome => _hasSeenWelcome;

  bool _isLoading = true;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedArea = allAreasLabel;
  String _selectedCategory = allCategoriesLabel;
  bool _openNowOnly = false;
  bool _openLateOnly = false;
  bool _indoorMallOnly = false;
  bool _unvisitedOnly = false;
  SpaQuickGoal? _quickGoal;
  int? _maxBudgetRm;
  SpaCrossingFilter _crossingFilter = SpaCrossingFilter.all;
  SpaAccessFilter _accessFilter = SpaAccessFilter.all;
  SpaSortOption _sortOption = SpaSortOption.topRated;
  ShortlistSort _shortlistSort = ShortlistSort.saved;

  int _currentTabIndex = 0;
  String? _selectedMapSpaId;
  int _mapFocusVersion = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Spa> get allSpas => _allSpas;

  Uint8List? customPhotoBytesFor(String spaId) => _customPhotoBytesBySpa[spaId];

  String? customPhotoUrlFor(String spaId) => _customPhotoUrlsBySpa[spaId];

  bool hasCustomPhoto(String spaId) =>
      _customPhotoBytesBySpa.containsKey(spaId) ||
      _customPhotoUrlsBySpa.containsKey(spaId);

  String? resolvedPhotoUrlFor(Spa spa) {
    final customUrl = _customPhotoUrlsBySpa[spa.id];
    if (customUrl != null) return customUrl;
    if (spa.imageUrl != null) return spa.imageUrl;
    final resource = spa.photoResourceName;
    if (resource == null) return null;
    return _sessionPhotoUrls[resource];
  }

  String? resolvedPhotoUrlForResource(String photoResourceName) {
    return _sessionPhotoUrls[photoResourceName];
  }

  void ensurePhotoLoaded(Spa spa) {
    final resource = spa.photoResourceName;
    if (resource != null) {
      ensurePhotoResourceLoaded(resource);
    }
  }

  void ensurePhotoResourceLoaded(String photoResourceName) {
    if (_sessionPhotoUrls.containsKey(photoResourceName) ||
        _inFlightPhotoKeys.contains(photoResourceName)) {
      return;
    }
    _inFlightPhotoKeys.add(photoResourceName);
    _repository
        .resolvePhotoUrl(photoResourceName)
        .then((resolved) {
          _inFlightPhotoKeys.remove(photoResourceName);
          if (resolved != null) {
            _sessionPhotoUrls[photoResourceName] = resolved;
            notifyListeners();
          }
        })
        .catchError((_) {
          _inFlightPhotoKeys.remove(photoResourceName);
        });
  }

  void _loadCustomPhotos() {
    final rawBytesJson = _preferences.getString(_customPhotoBytesStorageKey);
    if (rawBytesJson != null && rawBytesJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBytesJson);
        if (decoded is Map<String, dynamic>) {
          decoded.forEach((spaId, encoded) {
            if (encoded is String && encoded.isNotEmpty) {
              try {
                final bytes = base64Decode(encoded);
                if (bytes.isNotEmpty && bytes.length <= maxCustomPhotoBytes) {
                  _customPhotoBytesBySpa[spaId] = bytes;
                }
              } catch (_) {}
            }
          });
        }
      } catch (_) {}
    }

    final rawUrlsJson = _preferences.getString(_customPhotoUrlsStorageKey);
    if (rawUrlsJson != null && rawUrlsJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUrlsJson);
        if (decoded is Map<String, dynamic>) {
          decoded.forEach((spaId, url) {
            if (url is String) {
              final sanitized = Spa.sanitizeHttpsUrl(url);
              if (sanitized != null) {
                _customPhotoUrlsBySpa[spaId] = sanitized;
              }
            }
          });
        }
      } catch (_) {}
    }
  }

  Future<bool> setCustomPhotoBytes(String spaId, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxCustomPhotoBytes) {
      return false;
    }
    _customPhotoBytesBySpa[spaId] = bytes;
    _customPhotoUrlsBySpa.remove(spaId);
    notifyListeners();
    await _persistCustomPhotos();
    return true;
  }

  Future<bool> setCustomPhotoUrl(String spaId, String rawUrl) async {
    final sanitized = Spa.sanitizeHttpsUrl(rawUrl);
    if (sanitized == null) return false;
    _customPhotoUrlsBySpa[spaId] = sanitized;
    _customPhotoBytesBySpa.remove(spaId);
    notifyListeners();
    await _persistCustomPhotos();
    return true;
  }

  Future<void> clearCustomPhoto(String spaId) async {
    final removedBytes = _customPhotoBytesBySpa.remove(spaId) != null;
    final removedUrl = _customPhotoUrlsBySpa.remove(spaId) != null;
    if (!removedBytes && !removedUrl) return;
    notifyListeners();
    await _persistCustomPhotos();
  }

  Future<void> _persistCustomPhotos() async {
    final encodedBytesMap = <String, String>{
      for (final entry in _customPhotoBytesBySpa.entries)
        entry.key: base64Encode(entry.value),
    };
    await _preferences.setString(
      _customPhotoBytesStorageKey,
      jsonEncode(encodedBytesMap),
    );
    await _preferences.setString(
      _customPhotoUrlsStorageKey,
      jsonEncode(_customPhotoUrlsBySpa),
    );
  }

  String get searchQuery => _searchQuery;
  String get selectedArea => _selectedArea;
  String get selectedCategory => _selectedCategory;
  bool get openNowOnly => _openNowOnly;
  bool get openLateOnly => _openLateOnly;
  bool get indoorMallOnly => _indoorMallOnly;
  bool get unvisitedOnly => _unvisitedOnly;
  SpaQuickGoal? get quickGoal => _quickGoal;
  int? get maxBudgetRm => _maxBudgetRm;
  SpaCrossingFilter get crossingFilter => _crossingFilter;
  SpaAccessFilter get accessFilter => _accessFilter;
  SpaSortOption get sortOption => _sortOption;
  ShortlistSort get shortlistSort => _shortlistSort;

  int get currentTabIndex => _currentTabIndex;
  String? get selectedMapSpaId => _selectedMapSpaId;
  int get mapFocusVersion => _mapFocusVersion;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  int get favoriteCount => _favoriteIds.length;
  Set<String> get visitedIds => Set.unmodifiable(_visitedIds);
  int get visitedCount => _visitedIds.length;

  List<Spa> get recentlyViewedSpas {
    if (_recentlyViewedIds.isEmpty || _allSpas.isEmpty) return const [];
    final byId = {for (final spa in _allSpas) spa.id: spa};
    return _recentlyViewedIds
        .map((id) => byId[id])
        .whereType<Spa>()
        .toList(growable: false);
  }

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedArea != allAreasLabel ||
      _selectedCategory != allCategoriesLabel ||
      _openNowOnly ||
      _openLateOnly ||
      _indoorMallOnly ||
      _unvisitedOnly ||
      _quickGoal != null ||
      _maxBudgetRm != null ||
      _crossingFilter != SpaCrossingFilter.all ||
      _accessFilter != SpaAccessFilter.all;

  List<String> get availableAreas {
    final present = _allSpas.map((s) => s.area).toSet();
    final ordered = <String>[allAreasLabel];
    for (final area in preferredAreaOrder.skip(1)) {
      if (present.contains(area)) ordered.add(area);
    }
    for (final area in present) {
      if (!ordered.contains(area)) ordered.add(area);
    }
    return ordered;
  }

  List<String> get availableCategories {
    final categories = _allSpas.map((s) => s.category).toSet().toList()..sort();
    return [allCategoriesLabel, ...categories];
  }

  List<Spa> get filteredSpas {
    final now = _clock();
    final matches = _allSpas.where((spa) {
      if (_selectedArea != allAreasLabel && spa.area != _selectedArea) {
        return false;
      }
      if (_selectedCategory != allCategoriesLabel &&
          spa.category != _selectedCategory) {
        return false;
      }
      if (_crossingFilter == SpaCrossingFilter.causeway &&
          spa.prefersTuasCrossing) {
        return false;
      }
      if (_crossingFilter == SpaCrossingFilter.tuas &&
          !spa.prefersTuasCrossing) {
        return false;
      }
      if (_maxBudgetRm != null && spa.minPriceRm > _maxBudgetRm!) {
        return false;
      }
      if (_openNowOnly && !spa.isOpenAt(now)) {
        return false;
      }
      if (_openLateOnly && !spa.isOpenLate) {
        return false;
      }
      if (_indoorMallOnly && !spa.isIndoorOrMall) {
        return false;
      }
      if (_unvisitedOnly && _visitedIds.contains(spa.id)) {
        return false;
      }
      switch (_quickGoal) {
        case null:
          break;
        case SpaQuickGoal.deepMuscle:
          final isDeep =
              spa.category == 'Thai & Herbal' ||
              spa.category == 'Traditional Urut' ||
              spa.highlights.any((h) => h.toLowerCase().contains('deep'));
          if (!isDeep) return false;
        case SpaQuickGoal.footReflex:
          if (spa.category != 'Reflexology & Lounge') return false;
        case SpaQuickGoal.couples:
          if (!spa.hasCouplesSuite) return false;
        case SpaQuickGoal.lateNight:
          if (!spa.isOpenLate) return false;
        case SpaQuickGoal.rainyMall:
          if (!spa.isIndoorOrMall) return false;
      }
      switch (_accessFilter) {
        case SpaAccessFilter.all:
          break;
        case SpaAccessFilter.walkableCiq:
          if (!spa.isWalkableFromCiq) return false;
        case SpaAccessFilter.mallParking:
          if (!spa.hasMallOrEasyParking) return false;
        case SpaAccessFilter.couplesSuite:
          if (!spa.hasCouplesSuite) return false;
      }
      if (!spa.matchesSearch(_searchQuery)) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case SpaSortOption.topRated:
        matches.sort((a, b) {
          final ratingCmp = b.rating.compareTo(a.rating);
          if (ratingCmp != 0) return ratingCmp;
          return b.reviewCount.compareTo(a.reviewCount);
        });
      case SpaSortOption.lowestPrice:
        matches.sort((a, b) => a.minPriceRm.compareTo(b.minPriceRm));
      case SpaSortOption.mostReviewed:
        matches.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
      case SpaSortOption.alphabetical:
        matches.sort((a, b) => a.name.compareTo(b.name));
    }
    return matches;
  }

  List<Spa> get favoriteSpas {
    return _allSpas
        .where((spa) => _favoriteIds.contains(spa.id))
        .toList(growable: false);
  }

  Spa? get selectedMapSpa {
    if (_allSpas.isEmpty) return null;
    if (_selectedMapSpaId != null) {
      for (final spa in _allSpas) {
        if (spa.id == _selectedMapSpaId) return spa;
      }
    }
    return _allSpas.first;
  }

  Future<void> loadSpas() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _repository.fetchSpas();
      _allSpas = loaded;
      if (_allSpas.isNotEmpty && _selectedMapSpaId == null) {
        _selectedMapSpaId = _allSpas.first.id;
      }
    } catch (error) {
      _errorMessage = 'Unable to load Johor Bahru spa listings: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(String spaId) => _favoriteIds.contains(spaId);

  Future<bool> toggleFavorite(String spaId) async {
    final added = !_favoriteIds.contains(spaId);
    if (added) {
      _favoriteIds.add(spaId);
    } else {
      _favoriteIds.remove(spaId);
    }
    notifyListeners();
    await _preferences.setStringList(
      _favoritesStorageKey,
      _favoriteIds.toList(growable: false),
    );
    return added;
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void selectArea(String area) {
    if (_selectedArea == area) return;
    _selectedArea = area;
    notifyListeners();
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setCrossingFilter(SpaCrossingFilter filter) {
    if (_crossingFilter == filter) return;
    _crossingFilter = filter;
    notifyListeners();
  }

  void applyCrossingPreset(SpaCrossingFilter filter) {
    _selectedArea = allAreasLabel;
    _crossingFilter = filter;
    _currentTabIndex = 0;
    notifyListeners();
  }

  void setMaxBudgetRm(int? maxPriceRm) {
    if (_maxBudgetRm == maxPriceRm) return;
    _maxBudgetRm = maxPriceRm;
    notifyListeners();
  }

  void toggleOpenNowOnly() {
    _openNowOnly = !_openNowOnly;
    notifyListeners();
  }

  void toggleOpenLateOnly() {
    _openLateOnly = !_openLateOnly;
    notifyListeners();
  }

  void toggleIndoorMallOnly() {
    _indoorMallOnly = !_indoorMallOnly;
    notifyListeners();
  }

  void toggleUnvisitedOnly() {
    _unvisitedOnly = !_unvisitedOnly;
    notifyListeners();
  }

  void applyQuickGoal(SpaQuickGoal? goal) {
    _quickGoal = (_quickGoal == goal) ? null : goal;
    notifyListeners();
  }

  void setAccessFilter(SpaAccessFilter filter) {
    if (_accessFilter == filter) return;
    _accessFilter = filter;
    notifyListeners();
  }

  Future<void> setShortlistSort(ShortlistSort sort) async {
    if (_shortlistSort == sort) return;
    _shortlistSort = sort;
    notifyListeners();
    await _preferences.setString(_shortlistSortStorageKey, sort.name);
  }

  void setSortOption(SpaSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedArea = allAreasLabel;
    _selectedCategory = allCategoriesLabel;
    _openNowOnly = false;
    _openLateOnly = false;
    _indoorMallOnly = false;
    _unvisitedOnly = false;
    _quickGoal = null;
    _maxBudgetRm = null;
    _crossingFilter = SpaCrossingFilter.all;
    _accessFilter = SpaAccessFilter.all;
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void selectMapSpa(String spaId) {
    if (_selectedMapSpaId == spaId) return;
    _selectedMapSpaId = spaId;
    notifyListeners();
  }

  void focusSpaOnMap(Spa spa) {
    _selectedMapSpaId = spa.id;
    _currentTabIndex = 1;
    _mapFocusVersion++;
    notifyListeners();
  }

  bool isVisited(String spaId) => _visitedIds.contains(spaId);

  int? personalRatingFor(String spaId) => _personalRatingsById[spaId];

  Future<bool> toggleVisited(String spaId) async {
    final added = !_visitedIds.contains(spaId);
    if (added) {
      _visitedIds.add(spaId);
    } else {
      _visitedIds.remove(spaId);
    }
    notifyListeners();
    await _preferences.setStringList(
      _visitedStorageKey,
      _visitedIds.toList(growable: false),
    );
    return added;
  }

  Future<void> setPersonalRating(String spaId, int? rating) async {
    if (rating == null || rating < 1 || rating > 5) {
      _personalRatingsById.remove(spaId);
    } else {
      _personalRatingsById[spaId] = rating;
      _visitedIds.add(spaId);
      await _preferences.setStringList(
        _visitedStorageKey,
        _visitedIds.toList(growable: false),
      );
    }
    notifyListeners();
    await _preferences.setString(
      _personalRatingsStorageKey,
      jsonEncode(_personalRatingsById),
    );
  }

  Future<void> recordRecentlyViewed(String spaId) async {
    _recentlyViewedIds.remove(spaId);
    _recentlyViewedIds.insert(0, spaId);
    if (_recentlyViewedIds.length > maxRecentlyViewed) {
      _recentlyViewedIds.removeRange(
        maxRecentlyViewed,
        _recentlyViewedIds.length,
      );
    }
    notifyListeners();
    await _preferences.setStringList(
      _recentlyViewedStorageKey,
      _recentlyViewedIds,
    );
  }

  void _loadPersonalRatings() {
    final raw = _preferences.getString(_personalRatingsStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((key, value) {
          if (value is num && value >= 1 && value <= 5) {
            _personalRatingsById[key] = value.toInt();
          }
        });
      }
    } catch (_) {
      // Ignore malformed local personal ratings payload.
    }
  }

  String? noteFor(String spaId) {
    final note = _spaNotesById[spaId]?.trim();
    if (note == null || note.isEmpty) return null;
    return note;
  }

  void _loadSpaNotes() {
    final raw = _preferences.getString(_notesStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((key, value) {
          if (value is String && value.trim().isNotEmpty) {
            _spaNotesById[key] = value.trim();
          }
        });
      }
    } catch (_) {
      // Ignore malformed local notes payload.
    }
  }

  Future<void> markWelcomeSeen() async {
    if (_hasSeenWelcome) return;
    _hasSeenWelcome = true;
    notifyListeners();
    await _preferences.setBool(_welcomeSeenStorageKey, true);
  }

  Future<void> setSpaNote(String spaId, String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _spaNotesById.remove(spaId);
    } else {
      _spaNotesById[spaId] = trimmed;
    }
    notifyListeners();
    await _preferences.setString(_notesStorageKey, jsonEncode(_spaNotesById));
  }
}
