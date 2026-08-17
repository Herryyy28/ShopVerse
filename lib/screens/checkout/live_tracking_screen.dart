import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/core/theme/app_typography.dart';
import 'package:shopverse/services/delivery_tracking_service.dart';
import 'package:shopverse/widgets/premium_card.dart';

class LiveTrackingScreen extends StatefulWidget {
  final String orderId;
  const LiveTrackingScreen({super.key, required this.orderId});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen>
    with SingleTickerProviderStateMixin {
  final DeliveryTrackingService _trackingService = DeliveryTrackingService();
  StreamSubscription<LiveTrackingData>? _trackingSub;
  late AnimationController _pulseController;

  static const double _storeLat = 21.7645;
  static const double _storeLng = 72.1519;
  static const double _deliveryLat = 21.7700;
  static const double _deliveryLng = 72.1600;

  double _driverLat = 21.7645;
  double _driverLng = 72.1519;
  double _driverHeading = 45.0;

  double _distanceKm = 3.2;
  int _etaMin = 8;
  int _etaMax = 12;
  String _statusTitle = 'Driver has picked up your order';
  String? _delayReason;

  // Real Map View state
  double _mapCenterLat = 21.7672;
  double _mapCenterLng = 72.1560;
  double _mapZoom = 15.0;
  bool _isSatellite = false;

  final List<gmaps.LatLng> _routePoints = [
    const gmaps.LatLng(21.7645, 72.1519),
    const gmaps.LatLng(21.7658, 72.1535),
    const gmaps.LatLng(21.7672, 72.1550),
    const gmaps.LatLng(21.7680, 72.1565),
    const gmaps.LatLng(21.7689, 72.1578),
    const gmaps.LatLng(21.7695, 72.1590),
    const gmaps.LatLng(21.7700, 72.1600),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _startLiveStream();
  }

  void _startLiveStream() {
    _trackingSub = _trackingService.trackOrder(widget.orderId).listen((data) {
      if (!mounted) return;
      setState(() {
        _driverLat = data.driverLocation.latitude;
        _driverLng = data.driverLocation.longitude;
        _driverHeading = data.driverLocation.heading;
        _distanceKm = data.distanceKm;
        _etaMin = data.etaMinutesMin;
        _etaMax = data.etaMinutesMax;
        _statusTitle = data.latestEvent.description;
        _delayReason = data.latestEvent.delayReason;
      });
    });
  }

  @override
  void dispose() {
    _trackingSub?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _recenterOnDriver() {
    setState(() {
      _mapCenterLat = _driverLat;
      _mapCenterLng = _driverLng;
      _mapZoom = 15.5;
    });
  }

  void _zoomIn() {
    setState(() {
      _mapZoom = (_mapZoom + 1).clamp(12.0, 18.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _mapZoom = (_mapZoom - 1).clamp(12.0, 18.0);
    });
  }

  void _toggleMapType() {
    setState(() {
      _isSatellite = !_isSatellite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: Stack(
        children: [
          // ── Real Interactive Street Map Layer ──────────────────────────────
          Positioned.fill(
            child: _RealStreetTileMapView(
              centerLat: _mapCenterLat,
              centerLng: _mapCenterLng,
              zoom: _mapZoom,
              isSatellite: _isSatellite,
              isDark: isDark,
              storeLat: _storeLat,
              storeLng: _storeLng,
              deliveryLat: _deliveryLat,
              deliveryLng: _deliveryLng,
              driverLat: _driverLat,
              driverLng: _driverLng,
              driverHeading: _driverHeading,
              routePoints: _routePoints,
              pulseController: _pulseController,
              onPanUpdate: (dLat, dLng) {
                setState(() {
                  _mapCenterLat += dLat;
                  _mapCenterLng += dLng;
                });
              },
            ),
          ),

          // ── Top Navigation Bar ─────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface.withValues(alpha: 0.95)
                            : Colors.white.withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(
                          CupertinoIcons.chevron_left,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface.withValues(alpha: 0.95)
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Live Order #${widget.orderId.toUpperCase()}',
                                style: AppTypography.headline(
                                  isDark,
                                ).copyWith(fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: AppColors.success,
                                    size: 7,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'REAL-TIME GPS',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface.withValues(alpha: 0.95)
                            : Colors.white.withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          CupertinoIcons.question_circle,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        onPressed: () =>
                            _showProblemResolutionSheet(context, isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Map Floating Controls (Recenter, Zoom, Layer) ─────────────────
          Positioned(
            top: 90,
            right: 16,
            child: Column(
              children: [
                _buildMapControlBtn(
                  icon: _isSatellite
                      ? Icons.map_outlined
                      : Icons.satellite_alt_rounded,
                  tooltip: 'Toggle Satellite/Street',
                  onTap: _toggleMapType,
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildMapControlBtn(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Center on Rahul',
                  onTap: _recenterOnDriver,
                  isDark: isDark,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                _buildMapControlBtn(
                  icon: Icons.add,
                  tooltip: 'Zoom In',
                  onTap: _zoomIn,
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildMapControlBtn(
                  icon: Icons.remove,
                  tooltip: 'Zoom Out',
                  onTap: _zoomOut,
                  isDark: isDark,
                ),
              ],
            ),
          ),

          // ── Bottom Live Status & Delivery Details Card ────────────────────
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Delay reason banner if active
                if (_delayReason != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFFEEBA)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFF856404),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DELIVERY DELAYED',
                                style: TextStyle(
                                  color: Color(0xFF856404),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Reason: $_delayReason',
                                style: const TextStyle(
                                  color: Color(0xFF856404),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Real-time Delivery Progress Card
                PremiumCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.car_detailed,
                              color: AppColors.success,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _statusTitle,
                                  style: AppTypography.headline(isDark),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Text(
                                      '${_distanceKm.toStringAsFixed(1)} km remaining',
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const Text(
                                      ' • ',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    Text(
                                      'ETA $_etaMin–$_etaMax min',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white70
                                            : AppColors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface2
                                  : AppColors.surface2,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                CupertinoIcons.phone_fill,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              tooltip: 'Call Driver',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Calling Rahul (Delivery Partner)... 📞',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _showProblemResolutionSheet(context, isDark),
                              icon: const Icon(Icons.help_outline, size: 16),
                              label: const Text(
                                'Help & Issues',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                foregroundColor: isDark
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                side: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.25),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapControlBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required bool isDark,
    Color? color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: color ?? (isDark ? Colors.white : AppColors.textPrimary),
          size: 20,
        ),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }

  void _showProblemResolutionSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Order Problem Resolution',
              style: AppTypography.title3(isDark),
            ),
            const SizedBox(height: 8),
            Text(
              'Select an option to resolve any delivery or order issue quickly:',
              style: AppTypography.caption(isDark),
            ),
            const SizedBox(height: 20),
            _buildResolutionOption(
              icon: Icons.chat_bubble_outline,
              title: 'Contact Live Support',
              subtitle: 'Chat with customer care agent immediately',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Connecting to live support agent...'),
                  ),
                );
              },
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildResolutionOption(
              icon: Icons.report_problem_outlined,
              title: 'Report Delivery Issue',
              subtitle: 'Driver delayed, wrong address, or damaged package',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Issue reported. Priority ticket created.'),
                  ),
                );
              },
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            _buildResolutionOption(
              icon: Icons.refresh,
              title: 'Request Delivery Reschedule',
              subtitle: 'Pick a convenient time slot or delivery date',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reschedule request submitted.'),
                  ),
                );
              },
              isDark: isDark,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildResolutionOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.headline(
                      isDark,
                    ).copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.caption(isDark)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Real Interactive Slippy Street Map Engine (Standard Web Mercator Tiles)
// ─────────────────────────────────────────────────────────────────────────────

class _RealStreetTileMapView extends StatelessWidget {
  final double centerLat;
  final double centerLng;
  final double zoom;
  final bool isSatellite;
  final bool isDark;
  final double storeLat;
  final double storeLng;
  final double deliveryLat;
  final double deliveryLng;
  final double driverLat;
  final double driverLng;
  final double driverHeading;
  final List<gmaps.LatLng> routePoints;
  final AnimationController pulseController;
  final Function(double dLat, double dLng) onPanUpdate;

  const _RealStreetTileMapView({
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.isSatellite,
    required this.isDark,
    required this.storeLat,
    required this.storeLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.driverLat,
    required this.driverLng,
    required this.driverHeading,
    required this.routePoints,
    required this.pulseController,
    required this.onPanUpdate,
  });

  // Standard Web Mercator Projection formula
  static double _latToTileY(double lat, double z) {
    final latRad = lat * math.pi / 180.0;
    final n = math.pow(2.0, z);
    return (1.0 -
            math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
        2.0 *
        n;
  }

  static double _lngToTileX(double lng, double z) {
    final n = math.pow(2.0, z);
    return (lng + 180.0) / 360.0 * n;
  }

  static Offset _latLngToScreen(
    double lat,
    double lng,
    double cLat,
    double cLng,
    double z,
    Size size,
  ) {
    final cx = _lngToTileX(cLng, z) * 256.0;
    final cy = _latToTileY(cLat, z) * 256.0;
    final px = _lngToTileX(lng, z) * 256.0;
    final py = _latToTileY(lat, z) * 256.0;
    return Offset(size.width / 2.0 + (px - cx), size.height / 2.0 + (py - cy));
  }

  String _getTileUrl(int z, int x, int y) {
    if (isSatellite) {
      // Real Esri World Satellite Imagery (High resolution, free public worldwide)
      return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/$z/$y/$x';
    } else {
      // CartoDB Voyager Streets (Fast, ultra-crisp vector raster tiles)
      final sub = ['a', 'b', 'c', 'd'][(x + y) % 4];
      return 'https://$sub.basemaps.cartocdn.com/rastertiles/voyager/$z/$x/$y@2x.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final int zInt = zoom.floor();

        // Calculate tile coverage
        final centerTileX = _lngToTileX(centerLng, zInt.toDouble());
        final centerTileY = _latToTileY(centerLat, zInt.toDouble());

        final halfTilesW = (size.width / 256.0) / 2.0 + 1.0;
        final halfTilesH = (size.height / 256.0) / 2.0 + 1.0;

        final minTileX = (centerTileX - halfTilesW).floor();
        final maxTileX = (centerTileX + halfTilesW).ceil();
        final minTileY = (centerTileY - halfTilesH).floor();
        final maxTileY = (centerTileY + halfTilesH).ceil();

        final maxCoord = math.pow(2, zInt).toInt();

        // Screen positions of pins
        final storePos = _latLngToScreen(
          storeLat,
          storeLng,
          centerLat,
          centerLng,
          zoom,
          size,
        );
        final deliveryPos = _latLngToScreen(
          deliveryLat,
          deliveryLng,
          centerLat,
          centerLng,
          zoom,
          size,
        );
        final driverPos = _latLngToScreen(
          driverLat,
          driverLng,
          centerLat,
          centerLng,
          zoom,
          size,
        );

        return GestureDetector(
          onPanUpdate: (details) {
            // Convert pixel delta to lat/lng delta
            final degPerPixelLng = 360.0 / (256.0 * math.pow(2.0, zoom));
            final degPerPixelLat =
                degPerPixelLng * math.cos(centerLat * math.pi / 180.0);
            onPanUpdate(
              details.delta.dy * degPerPixelLat * 0.8,
              -details.delta.dx * degPerPixelLng * 0.8,
            );
          },
          child: Stack(
            children: [
              // 1. Real Street Map Tile Images Layer
              Container(
                color: isDark
                    ? const Color(0xFF1E222D)
                    : const Color(0xFFE5E7EB),
              ),
              ..._buildTileWidgets(
                zInt,
                minTileX,
                maxTileX,
                minTileY,
                maxTileY,
                maxCoord,
                centerTileX,
                centerTileY,
                size,
              ),

              // 2. Real Route Polyline CustomPainter
              CustomPaint(
                size: size,
                painter: _RealRoutePainter(
                  routeScreenPoints: routePoints
                      .map(
                        (p) => _latLngToScreen(
                          p.latitude,
                          p.longitude,
                          centerLat,
                          centerLng,
                          zoom,
                          size,
                        ),
                      )
                      .toList(),
                ),
              ),

              // 3. Warehouse Hub Pin
              Positioned(
                left: storePos.dx - 45,
                top: storePos.dy - 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_rounded,
                            size: 12,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Warehouse Hub',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),

              // 4. Customer Delivery Address Pin
              Positioned(
                left: deliveryPos.dx - 55,
                top: deliveryPos.dy - 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.home_rounded,
                            size: 12,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Your Delivery Address',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.success.withValues(alpha: 0.4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),

              // 5. Real-Time Moving Driver Marker (Rahul)
              Positioned(
                left: driverPos.dx - 32,
                top: driverPos.dy - 32,
                child: AnimatedBuilder(
                  animation: pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (pulseController.value * 0.5);
                    final opacity = (1.0 - pulseController.value).clamp(
                      0.0,
                      1.0,
                    );

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Pulsing GPS radar wave
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(
                                alpha: opacity * 0.35,
                              ),
                            ),
                          ),
                        ),
                        // Driver car marker with heading rotation
                        Transform.rotate(
                          angle: driverHeading * math.pi / 180.0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 14,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              CupertinoIcons.car_detailed,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildTileWidgets(
    int z,
    int minX,
    int maxX,
    int minY,
    int maxY,
    int maxCoord,
    double centerTileX,
    double centerTileY,
    Size size,
  ) {
    final List<Widget> tiles = [];

    for (int x = minX; x <= maxX; x++) {
      for (int y = minY; y <= maxY; y++) {
        if (y < 0 || y >= maxCoord) continue;
        final wrappedX = (x % maxCoord + maxCoord) % maxCoord;

        final posX = size.width / 2.0 + (x - centerTileX) * 256.0;
        final posY = size.height / 2.0 + (y - centerTileY) * 256.0;

        final url = _getTileUrl(z, wrappedX, y);

        tiles.add(
          Positioned(
            left: posX,
            top: posY,
            width: 256.0,
            height: 256.0,
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (context, _) => Container(
                color: isDark
                    ? const Color(0xFF1E222D)
                    : const Color(0xFFE5E7EB),
              ),
              errorWidget: (context, _, _) => Container(
                color: isDark
                    ? const Color(0xFF1E222D)
                    : const Color(0xFFE5E7EB),
              ),
            ),
          ),
        );
      }
    }
    return tiles;
  }
}

class _RealRoutePainter extends CustomPainter {
  final List<Offset> routeScreenPoints;

  _RealRoutePainter({required this.routeScreenPoints});

  @override
  void paint(Canvas canvas, Size size) {
    if (routeScreenPoints.length < 2) return;

    final path = Path()
      ..moveTo(routeScreenPoints.first.dx, routeScreenPoints.first.dy);
    for (int i = 1; i < routeScreenPoints.length; i++) {
      path.lineTo(routeScreenPoints[i].dx, routeScreenPoints[i].dy);
    }

    // Outer route glow
    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, glowPaint);

    // Main route line
    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // Waypoint dots
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final dotStroke = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var pt in routeScreenPoints) {
      canvas.drawCircle(pt, 4, dotPaint);
      canvas.drawCircle(pt, 4, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _RealRoutePainter oldDelegate) {
    return true;
  }
}
