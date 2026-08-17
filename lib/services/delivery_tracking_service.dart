import 'dart:async';

enum DeliveryEventStatus {
  confirmed,
  packed,
  shipped,
  driverAssigned,
  driverPickedUp,
  driverNearby,
  delayed,
  arrived,
  delivered,
}

class DeliveryLocation {
  final double latitude;
  final double longitude;
  final double heading;

  DeliveryLocation(this.latitude, this.longitude, {this.heading = 45.0});
}

class DeliveryEvent {
  final DeliveryEventStatus status;
  final DateTime timestamp;
  final String description;
  final String? delayReason;

  DeliveryEvent({
    required this.status,
    required this.timestamp,
    required this.description,
    this.delayReason,
  });
}

class LiveTrackingData {
  final DeliveryLocation driverLocation;
  final double distanceKm;
  final int etaMinutesMin;
  final int etaMinutesMax;
  final DeliveryEvent latestEvent;

  LiveTrackingData({
    required this.driverLocation,
    required this.distanceKm,
    required this.etaMinutesMin,
    required this.etaMinutesMax,
    required this.latestEvent,
  });
}

class DeliveryTrackingService {
  // Realistic turn-by-turn route coordinates (Bhavnagar city main roads from Hub to Subhashnagar)
  static final List<DeliveryLocation> routeWaypoints = [
    DeliveryLocation(21.7645, 72.1519, heading: 60.0), // Warehouse Hub
    DeliveryLocation(21.7658, 72.1535, heading: 45.0), // Turning onto Ring Road
    DeliveryLocation(
      21.7672,
      72.1550,
      heading: 50.0,
    ), // Passing Commercial Crossroad
    DeliveryLocation(21.7680, 72.1565, heading: 75.0), // Main Market Avenue
    DeliveryLocation(21.7689, 72.1578, heading: 30.0), // Entering Sector 4
    DeliveryLocation(
      21.7695,
      72.1590,
      heading: 40.0,
    ), // Turning into Green Avenue
    DeliveryLocation(21.7700, 72.1600, heading: 0.0), // Destination House #102
  ];

  Stream<LiveTrackingData> trackOrder(String orderId) async* {
    int index = 0;
    final totalSteps = routeWaypoints.length;

    while (index < totalSteps) {
      final currentLoc = routeWaypoints[index];
      final remainingKm = (3.2 * (totalSteps - 1 - index) / (totalSteps - 1))
          .clamp(0.0, 3.2);

      DeliveryEventStatus status;
      String description;
      String? delayReason;

      if (index == 0) {
        status = DeliveryEventStatus.driverPickedUp;
        description = "Driver has picked up your order";
      } else if (index < totalSteps - 2) {
        status = DeliveryEventStatus.driverPickedUp;
        description =
            "Driver is on the way (${remainingKm.toStringAsFixed(1)} km away)";
      } else if (index == totalSteps - 2) {
        status = DeliveryEventStatus.driverNearby;
        description = "Driver is entering your neighborhood";
      } else {
        status = DeliveryEventStatus.arrived;
        description = "Driver has arrived at your address!";
      }

      final etaMin = (remainingKm * 3.5).round();
      final etaMax = etaMin + 3;

      yield LiveTrackingData(
        driverLocation: currentLoc,
        distanceKm: double.parse(remainingKm.toStringAsFixed(1)),
        etaMinutesMin: etaMin < 1 ? 1 : etaMin,
        etaMinutesMax: etaMax < 3 ? 3 : etaMax,
        latestEvent: DeliveryEvent(
          status: status,
          timestamp: DateTime.now(),
          description: description,
          delayReason: delayReason,
        ),
      );

      // Advance route every 2.5 seconds for active real-time simulation
      await Future.delayed(const Duration(milliseconds: 2500));
      index = (index + 1) % totalSteps;
    }
  }

  Future<List<DeliveryEvent>> getOrderTimeline(String orderId) async {
    return [
      DeliveryEvent(
        status: DeliveryEventStatus.confirmed,
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        description: "Order Confirmed & Payment Verified",
      ),
      DeliveryEvent(
        status: DeliveryEventStatus.packed,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        description: "Package Inspected & Sealed at Hub",
      ),
      DeliveryEvent(
        status: DeliveryEventStatus.shipped,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        description: "Dispatched with Rahul (EV 2-Wheeler)",
      ),
    ];
  }
}
