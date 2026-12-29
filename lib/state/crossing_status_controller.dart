import 'package:flutter/foundation.dart';

import '../models/crossing_status.dart';
import '../repositories/crossing_repository.dart';

class CrossingStatusController extends ChangeNotifier {
  CrossingStatusController({required this._repository});

  final CrossingRepository _repository;

  CrossingSnapshot _snapshot = const CrossingSnapshot(
    cameras: LtaCrossingRepository.defaultCameraCatalog,
  );
  CheckpointSide _selectedSide = CheckpointSide.causeway;
  bool _isLoading = false;
  bool _hasLoadedOnce = false;

  CrossingSnapshot get snapshot => _snapshot;
  CheckpointSide get selectedSide => _selectedSide;
  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;

  void selectSide(CheckpointSide side) {
    if (_selectedSide == side) return;
    _selectedSide = side;
    notifyListeners();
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
