import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/crossing_status.dart';
import '../models/spa.dart';

abstract class CrossingRepository {
  Future<CrossingSnapshot> fetchCheckpointCameras();
}

/// Fetches live Singapore–Johor border traffic camera snapshots from Singapore's
/// keyless LTA `data.gov.sg` open-data endpoint.
class LtaCrossingRepository implements CrossingRepository {
  LtaCrossingRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri trafficImagesEndpoint = Uri.https(
    'api.data.gov.sg',
    '/v1/transport/traffic-images',
  );

  static const List<CheckpointCamera> defaultCameraCatalog = [
    CheckpointCamera(
      cameraId: '2701',
      label: 'Woodlands Causeway',
      direction: 'Towards Johor Bahru',
      side: CheckpointSide.causeway,
    ),
    CheckpointCamera(
      cameraId: '2702',
      label: 'Woodlands Checkpoint',
      direction: 'Towards BKE / Singapore',
      side: CheckpointSide.causeway,
    ),
    CheckpointCamera(
      cameraId: '2704',
      label: 'Woodlands Flyover',
      direction: 'Approaching Checkpoint',
      side: CheckpointSide.causeway,
    ),
    CheckpointCamera(
      cameraId: '4703',
      label: 'Tuas Second Link',
      direction: 'Towards Malaysia / AYE',
      side: CheckpointSide.tuas,
    ),
    CheckpointCamera(
      cameraId: '4712',
      label: 'Tuas Checkpoint East',
      direction: 'Towards Johor / 2nd Link',
      side: CheckpointSide.tuas,
    ),
    CheckpointCamera(
      cameraId: '4713',
      label: 'Tuas Checkpoint West',
      direction: 'Towards Singapore',
      side: CheckpointSide.tuas,
    ),
  ];

  @override
  Future<CrossingSnapshot> fetchCheckpointCameras() async {
    try {
      final response = await _client
          .get(trafficImagesEndpoint)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return _offlineFallback(
          'Live LTA feed returned HTTP ${response.statusCode}. Use OneMotoring or Google Maps traffic below.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return _offlineFallback(
          'Unexpected LTA response format. Use live map links below.',
        );
      }

      final items = decoded['items'] as List<dynamic>? ?? const [];
      if (items.isEmpty || items.first is! Map<String, dynamic>) {
        return _offlineFallback('No camera frames currently published by LTA.');
      }

      final latestItem = items.first as Map<String, dynamic>;
      final feedTimestamp = DateTime.tryParse(
        latestItem['timestamp'] as String? ?? '',
      );
      final rawCameras =
          latestItem['cameras'] as List<dynamic>? ?? const <dynamic>[];

      final liveById = <String, Map<String, dynamic>>{};
      for (final item in rawCameras.whereType<Map<String, dynamic>>()) {
        final id = item['camera_id'] as String?;
        if (id != null && id.isNotEmpty) {
          liveById[id] = item;
        }
      }

      final merged = defaultCameraCatalog
          .map((template) {
            final live = liveById[template.cameraId];
            if (live == null) {
              return template;
            }
            final safeImage = Spa.sanitizeHttpsUrl(live['image'] as String?);
            final camTime = DateTime.tryParse(
              live['timestamp'] as String? ?? '',
            );
            return template.copyWith(
              imageUrl: safeImage,
              capturedAt: camTime ?? feedTimestamp,
              isLive: safeImage != null,
            );
          })
          .toList(growable: false);

      final hasAnyLive = merged.any((c) => c.isLive);
      return CrossingSnapshot(
        cameras: merged,
        fetchedAt: feedTimestamp,
        isFromLiveFeed: hasAnyLive,
        notice: hasAnyLive ? null : 'LTA checkpoint cameras are temporarily paused. Check OneMotoring or Google Maps below.',
      );
    } catch (_) {
      return _offlineFallback(
        'Offline or unable to reach LTA data.gov.sg right now. Tap Refresh or open live links below.',
      );
    }
  }

  static CrossingSnapshot _offlineFallback(String notice) {
    return CrossingSnapshot(
      cameras: defaultCameraCatalog,
      isFromLiveFeed: false,
      notice: notice,
    );
  }
}
