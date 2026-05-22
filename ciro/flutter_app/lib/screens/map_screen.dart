import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../providers/crisis_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  // Map viewport: Islamabad area
  static const double _mapCenterLat = 33.6844;
  static const double _mapCenterLng = 73.0479;
  static const double _mapSpanLat = 0.12; // ~13km vertical
  static const double _mapSpanLng = 0.10; // ~9km horizontal

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Offset _latLngToOffset(double lat, double lng, Size size) {
    final x = ((lng - (_mapCenterLng - _mapSpanLng / 2)) / _mapSpanLng) * size.width;
    final y = (1.0 - (lat - (_mapCenterLat - _mapSpanLat / 2)) / _mapSpanLat) * size.height;
    return Offset(x.clamp(0, size.width), y.clamp(0, size.height));
  }

  @override
  Widget build(BuildContext context) {
    final crisesAsync = ref.watch(activeCrisesProvider);
    final unitsAsync = ref.watch(unitsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      appBar: AppBar(
        title: Text('LIVE OPERATIONS MAP',
            style: GoogleFonts.spaceGrotesk(
                fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Legend bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.bgCard,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _legendItem(Colors.red, 'Crisis Zone'),
                _legendItem(Colors.orange, 'Dispatched'),
                _legendItem(Colors.green, 'Available'),
                _legendItem(Colors.blue, 'On Scene'),
              ],
            ),
          ),
          // Map area
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                return Stack(
                  children: [
                    // Dark map background with grid
                    CustomPaint(
                      size: size,
                      painter: _MapGridPainter(),
                    ),
                    // Road labels
                    ..._buildRoadLabels(size),
                    // Crisis zones
                    ...crisesAsync.when(
                      data: (crises) => crises.map((c) {
                        final pos = _latLngToOffset(c.affectedLat, c.affectedLng, size);
                        return _buildCrisisMarker(pos, c.crisisTypeLabel, c.severity, c.affectedRadiusKm);
                      }).toList(),
                      loading: () => <Widget>[],
                      error: (_, __) => <Widget>[],
                    ),
                    // Unit markers
                    ...unitsAsync.when(
                      data: (units) => units.map((u) {
                        final pos = _latLngToOffset(u.currentLat, u.currentLng, size);
                        return _buildUnitMarker(pos, u.name, u.status, u.typeIcon);
                      }).toList(),
                      loading: () => <Widget>[],
                      error: (_, __) => <Widget>[],
                    ),
                    // Center crosshair
                    Center(
                      child: Container(
                        width: 12, height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24, width: 1),
                        ),
                      ),
                    ),
                    // "Islamabad" label
                    Positioned(
                      bottom: 12, right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('ISLAMABAD SECTOR MAP',
                            style: GoogleFonts.spaceMono(
                                fontSize: 10, color: Colors.white54)),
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
  }

  List<Widget> _buildRoadLabels(Size size) {
    final roads = [
      {'name': 'IJP Road', 'lat': 33.670, 'lng': 73.040},
      {'name': 'Srinagar Hwy', 'lat': 33.710, 'lng': 73.035},
      {'name': 'Margalla Rd', 'lat': 33.730, 'lng': 73.060},
      {'name': 'G-10 Markaz', 'lat': 33.684, 'lng': 73.048},
      {'name': 'Constitution Ave', 'lat': 33.700, 'lng': 73.055},
    ];
    return roads.map((r) {
      final pos = _latLngToOffset(
        (r['lat'] as double),
        (r['lng'] as double),
        size,
      );
      return Positioned(
        left: pos.dx - 30,
        top: pos.dy - 6,
        child: Text(
          r['name'] as String,
          style: GoogleFonts.spaceMono(
              fontSize: 8, color: Colors.white24, fontWeight: FontWeight.w500),
        ),
      );
    }).toList();
  }

  Widget _buildCrisisMarker(Offset pos, String label, String severity, double radiusKm) {
    final color = severity == 'CRITICAL'
        ? Colors.red
        : severity == 'HIGH'
            ? Colors.orange
            : Colors.yellow;
    final radiusPx = (radiusKm * 40).clamp(30.0, 120.0);

    return Positioned(
      left: pos.dx - radiusPx / 2,
      top: pos.dy - radiusPx / 2,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final scale = 1.0 + _pulseController.value * 0.15;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: radiusPx,
              height: radiusPx,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15 + _pulseController.value * 0.1),
                border: Border.all(
                  color: color.withValues(alpha: 0.6),
                  width: 2,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: color, size: 16),
                    if (radiusPx > 50)
                      Text(label,
                          style: GoogleFonts.inter(
                              fontSize: 7,
                              color: color,
                              fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUnitMarker(Offset pos, String name, String status, String icon) {
    final color = status == 'dispatched'
        ? Colors.orange
        : status == 'on_scene'
            ? Colors.blue
            : Colors.green;
    return Positioned(
      left: pos.dx - 16,
      top: pos.dy - 16,
      child: Tooltip(
        message: '$name ($status)',
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(icon, style: const TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dark gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0a1628), Color(0xFF0d1f3c), Color(0xFF0a1628)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1a2a4a)
      ..strokeWidth = 0.5;
    const gridSpacing = 40.0;
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Simulated road lines
    final roadPaint = Paint()
      ..color = const Color(0xFF2a3a5a)
      ..strokeWidth = 2;
    // IJP Road (horizontal)
    canvas.drawLine(
        Offset(0, size.height * 0.6),
        Offset(size.width, size.height * 0.55),
        roadPaint);
    // Srinagar Highway (diagonal)
    canvas.drawLine(
        Offset(size.width * 0.1, size.height * 0.3),
        Offset(size.width * 0.9, size.height * 0.2),
        roadPaint);
    // Constitution Ave (horizontal)
    canvas.drawLine(
        Offset(size.width * 0.2, size.height * 0.45),
        Offset(size.width * 0.8, size.height * 0.42),
        roadPaint);
    // Margalla Road
    canvas.drawLine(
        Offset(size.width * 0.3, size.height * 0.1),
        Offset(size.width * 0.85, size.height * 0.15),
        roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
