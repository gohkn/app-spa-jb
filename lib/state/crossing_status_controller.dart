import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/crossing_status.dart';
import '../repositories/crossing_repository.dart';

class CrossingStatusController extends ChangeNotifier {
  CrossingStatusController({required this._repository, this.preferences}) {
    final savedSide = preferences?.getString(_sideStorageKey);
    if (savedSide == CheckpointSide.tuas.name) {
      _selectedSide = CheckpointSide.tuas;
    }
    final savedPin = preferences?.getString(_pinnedCamStorageKey);
    if (savedPin != null && savedPin.isNotEmpty) {
      _pinnedCameraId = savedPin;
    }
    final savedChecklist = preferences?.getStringList(_checklistStorageKey);
    if (savedChecklist != null) {
      _checkedBorderItems.addAll(savedChecklist);
    }
  }

  static const String _sideStorageKey = 'jb_crossing_side_v1';
  static const String _pinnedCamStorageKey = 'jb_crossing_pinned_cam_v1';
  static const String _checklistStorageKey = 'jb_crossing_checklist_v1';

  static const List<String> borderChecklistItems = [
    'MyICA QR Code (individual or group)',
    'Physical Passport (6+ months validity)',
    'VEP / Autopass Card (if driving)',
    "Touch 'n Go eWallet (for tolls & parking)",
  ];

  final CrossingRepository _repository;
  final SharedPreferences? preferences;

  CrossingSnapshot _snapshot = const CrossingSnapshot(
    cameras: LtaCrossingRepository.defaultCameraCatalog,
  );
  CheckpointSide _selectedSide = CheckpointSide.causeway;
  String? _pinnedCameraId;
  final Set<String> _checkedBorderItems = <String>{};
  bool _isLoading = false;
  bool _hasLoadedOnce = false;

  CrossingSnapshot get snapshot => _snapshot;
  CheckpointSide get selectedSide => _selectedSide;
  String? get pinnedCameraId => _pinnedCameraId;
  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;

  bool isChecklistItemChecked(String item) =>
      _checkedBorderItems.contains(item);

  int get checkedChecklistCount => _checkedBorderItems.length;

  List<CheckpointCamera> orderedCamerasFor(CheckpointSide side) {
    final list = _snapshot.camerasFor(side);
    final pin = _pinnedCameraId;
    if (pin == null) return list;
    final idx = list.indexWhere((c) => c.cameraId == pin);
    if (idx <= 0) return list;
    return [list[idx], ...list.take(idx), ...list.skip(idx + 1)];
  }

  Future<void> togglePinCamera(String cameraId) async {
    _pinnedCameraId = _pinnedCameraId == cameraId ? null : cameraId;
    notifyListeners();
    if (_pinnedCameraId == null) {
      await preferences?.remove(_pinnedCamStorageKey);
    } else {
      await preferences?.setString(_pinnedCamStorageKey, _pinnedCameraId!);
    }
  }

  Future<void> toggleChecklistItem(String item) async {
    if (_checkedBorderItems.contains(item)) {
      _checkedBorderItems.remove(item);
    } else {
      _checkedBorderItems.add(item);
    }
    notifyListeners();
    await preferences?.setStringList(
      _checklistStorageKey,
      _checkedBorderItems.toList(growable: false),
    );
  }

  void selectSide(CheckpointSide side) {
    if (_selectedSide == side) return;
    _selectedSide = side;
    notifyListeners();
    preferences?.setString(_sideStorageKey, side.name);
  }

  Future<void> ensureLoaded() async {
    if (_hasLoadedOnce || _isLoading) return;
    await refresh();
  }

  Future<void> refresh() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      _snapshot = await _repository.fetchCheckpointCameras();
      _hasLoadedOnce = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
