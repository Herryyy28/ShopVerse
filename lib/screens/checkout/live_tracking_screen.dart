import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/widgets/premium_card.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String orderId;
  const LiveTrackingScreen({super.key, required this.orderId});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  GoogleMapController? _mapController;

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
  
  // Set default coordinates (e.g. Mumbai/Delhi central points for demo)
  static const LatLng _storeLocation = LatLng(19.0760, 72.8777);
  static const LatLng _deliveryLocation = LatLng(19.0820, 72.8820);
  
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _markers.add(
      const Marker(
        markerId: MarkerId('store'),
        position: _storeLocation,
        infoWindow: InfoWindow(title: 'Warehouse/Store'),
      ),
    );
    _markers.add(
      const Marker(
        markerId: MarkerId('delivery'),
        position: _deliveryLocation,
        infoWindow: InfoWindow(title: 'Your Location'),
      ),
    );

    _polylines.add(
      const Polyline(
        polylineId: PolylineId('route'),
        points: [_storeLocation, _deliveryLocation],
        color: AppColors.primary,
        width: 5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.backgroundColor,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _storeLocation,
              zoom: 14.5,
            ),
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CupertinoNavigationBar(
              backgroundColor: isDark 
                  ? AppColors.darkBackground.withOpacity(0.85) 
                  : AppColors.backgroundColor.withOpacity(0.85),
              middle: Text('Live Tracking', style: AppTypography.headline(isDark)),
            ),
          ),
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: PremiumCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(CupertinoIcons.car_detailed, color: AppColors.success),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Rahul Sharma', style: AppTypography.headline(isDark)),
                        Text('On the way • 4 mins away', style: AppTypography.caption(isDark)),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(CupertinoIcons.phone_fill, color: AppColors.primary),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
