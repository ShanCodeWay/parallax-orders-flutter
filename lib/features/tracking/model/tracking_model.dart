import '../../../core/errors/app_exception.dart';

/// A coordinate on the map.
class TrackingPoint {
  const TrackingPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  factory TrackingPoint.fromJson(Map<String, dynamic> json) => TrackingPoint(
        (json['lat'] as num).toDouble(),
        (json['lng'] as num).toDouble(),
      );
}

/// A named start or end point of the delivery.
class TrackingPlace {
  const TrackingPlace({required this.name, required this.point});

  final String name;
  final TrackingPoint point;

  factory TrackingPlace.fromJson(Map<String, dynamic> json) => TrackingPlace(
        name: json['name'] as String,
        point: TrackingPoint.fromJson(json),
      );
}

/// Where an order is on its way from the origin to the destination.
class TrackingModel {
  const TrackingModel({
    required this.orderNumber,
    required this.status,
    required this.origin,
    required this.destination,
    required this.current,
    required this.waypoints,
    this.estimatedDelivery,
    this.updatedAt,
  });

  final String orderNumber;
  final String status;
  final TrackingPlace origin;
  final TrackingPlace destination;

  /// Current position of the vehicle.
  final TrackingPoint current;

  /// The planned route, in order, from origin to destination.
  final List<TrackingPoint> waypoints;

  final DateTime? estimatedDelivery;
  final DateTime? updatedAt;

  /// Builds the model from an order document (it has a "tracking" map).
  factory TrackingModel.fromOrderJson(Map<String, dynamic> order) {
    final raw = order['tracking'];
    if (raw is! Map<String, dynamic>) {
      throw const AppException('Tracking is not available for this order yet.');
    }
    try {
      final current = raw['current'] as Map<String, dynamic>;
      return TrackingModel(
        orderNumber: order['orderNumber'] as String,
        status: order['status'] as String,
        estimatedDelivery: DateTime.tryParse(raw['estimatedDelivery'] as String? ?? ''),
        updatedAt: DateTime.tryParse(current['updatedAt'] as String? ?? ''),
        origin: TrackingPlace.fromJson(raw['origin'] as Map<String, dynamic>),
        destination: TrackingPlace.fromJson(raw['destination'] as Map<String, dynamic>),
        current: TrackingPoint.fromJson(current),
        waypoints: [
          for (final p in raw['waypoints'] as List)
            TrackingPoint.fromJson(p as Map<String, dynamic>),
        ],
      );
    } on TypeError {
      throw const AppException('Received unexpected tracking data.');
    }
  }

  /// Index of the route point closest to the current position.
  int get currentIndex {
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < waypoints.length; i++) {
      final dLat = waypoints[i].lat - current.lat;
      final dLng = waypoints[i].lng - current.lng;
      final distance = dLat * dLat + dLng * dLng;
      if (distance < bestDistance) {
        best = i;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// The part of the route already travelled, ending at the vehicle.
  List<TrackingPoint> get traveled => [
        ...waypoints.take(currentIndex + 1),
        current,
      ];

  /// The part of the route still to go, starting at the vehicle.
  List<TrackingPoint> get remaining => [
        current,
        ...waypoints.skip(currentIndex + 1),
      ];

  /// 0.0 to 1.0 progress along the route.
  double get progress {
    if (status == 'Delivered') return 1;
    if (waypoints.length < 2) return 0;
    return currentIndex / (waypoints.length - 1);
  }

  /// Every point that should be visible when the map first opens.
  List<TrackingPoint> get allPoints => [
        origin.point,
        destination.point,
        current,
        ...waypoints,
      ];
}