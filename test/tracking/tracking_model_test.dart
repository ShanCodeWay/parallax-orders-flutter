import 'package:flutter_test/flutter_test.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/features/tracking/model/tracking_model.dart';

Map<String, dynamic> orderJson({
  String status = 'Cancelled',
  int currentWaypoint = 2,
}) {
  final waypoints = <Map<String, dynamic>>[
    {'lat': 6.86, 'lng': 79.89},
    {'lat': 6.87, 'lng': 79.88},
    {'lat': 6.88, 'lng': 79.87},
    {'lat': 6.89, 'lng': 79.86},
  ];
  return <String, dynamic>{
    'orderNumber': 'CFC0060300',
    'status': status,
    'tracking': <String, dynamic>{
      'estimatedDelivery': '2023-06-05T14:49:00',
      'origin': {'name': 'Nugegoda', 'lat': 6.86, 'lng': 79.89},
      'destination': {'name': 'Colombo 01', 'lat': 6.89, 'lng': 79.86},
      'current': {
        'lat': waypoints[currentWaypoint]['lat'],
        'lng': waypoints[currentWaypoint]['lng'],
        'updatedAt': '2023-06-03T14:49:00',
      },
      'waypoints': waypoints,
    },
  };
}

void main() {
  test('fromOrderJson reads places, status, times and waypoints', () {
    final t = TrackingModel.fromOrderJson(orderJson());

    expect(t.orderNumber, 'CFC0060300');
    expect(t.status, 'Cancelled');
    expect(t.origin.name, 'Nugegoda');
    expect(t.destination.name, 'Colombo 01');
    expect(t.waypoints, hasLength(4));
    expect(t.estimatedDelivery, DateTime(2023, 6, 5, 14, 49));
    expect(t.updatedAt, DateTime(2023, 6, 3, 14, 49));
  });

  test('the route is split at the vehicle position', () {
    final t = TrackingModel.fromOrderJson(orderJson(currentWaypoint: 2));

    expect(t.currentIndex, 2);
    // waypoints 0..2 plus the vehicle itself
    expect(t.traveled, hasLength(4));
    expect(t.traveled.last.lat, t.current.lat);
    // the vehicle plus waypoint 3
    expect(t.remaining, hasLength(2));
    expect(t.remaining.first.lat, t.current.lat);
    expect(t.remaining.last.lat, 6.89);
  });

  test('progress is a fraction of the route, and 1.0 when delivered', () {
    final middle = TrackingModel.fromOrderJson(orderJson(currentWaypoint: 2));
    expect(middle.progress, closeTo(2 / 3, 0.001));

    final start = TrackingModel.fromOrderJson(orderJson(status: 'Confirmed', currentWaypoint: 0));
    expect(start.progress, 0);

    final done = TrackingModel.fromOrderJson(orderJson(status: 'Delivered', currentWaypoint: 1));
    expect(done.progress, 1);
  });

  test('allPoints includes origin, destination, vehicle and the route', () {
    final t = TrackingModel.fromOrderJson(orderJson());
    expect(t.allPoints, hasLength(7));
  });

  test('an order without tracking data throws a friendly error', () {
    expect(
      () => TrackingModel.fromOrderJson({'orderNumber': 'CFC1', 'status': 'Draft'}),
      throwsA(isA<AppException>()),
    );
  });
}