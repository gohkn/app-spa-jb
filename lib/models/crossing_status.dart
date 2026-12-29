import 'spa.dart';

enum CheckpointSide {
  causeway('Woodlands Causeway', 'Johor Bahru CIQ / JB Sentral'),
  tuas('Tuas Second Link', 'Tanjung Kupang / Iskandar Puteri');

  const CheckpointSide(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

class CheckpointCamera {
  const CheckpointCamera({
    required this.cameraId,
    required this.label,
    required this.direction,
    required this.side,
    this.imageUrl,
    this.capturedAt,
    this.isLive = false,
  });

  final String cameraId;
  final String label;
  final String direction;
  final CheckpointSide side;
  final String? imageUrl;
  final DateTime? capturedAt;
  final bool isLive;

  CheckpointCamera copyWith({
    String? imageUrl,
    DateTime? capturedAt,
    bool? isLive,
  }) {
    return CheckpointCamera(
      cameraId: cameraId,
      label: label,
      direction: direction,
      side: side,
      imageUrl: Spa.sanitizeHttpsUrl(imageUrl ?? this.imageUrl),
      capturedAt: capturedAt ?? this.capturedAt,
      isLive: isLive ?? this.isLive,
    );
  }
}

class CrossingSnapshot {
  const CrossingSnapshot({
    required this.cameras,
    this.fetchedAt,
    this.isFromLiveFeed = false,
    this.notice,
  });

  final List<CheckpointCamera> cameras;
  final DateTime? fetchedAt;
  final bool isFromLiveFeed;
  final String? notice;

  List<CheckpointCamera> camerasFor(CheckpointSide side) {
    return cameras.where((c) => c.side == side).toList(growable: false);
  }

  int liveCountFor(CheckpointSide side) {
    return cameras.where((c) => c.side == side && c.isLive).length;
  }
}
