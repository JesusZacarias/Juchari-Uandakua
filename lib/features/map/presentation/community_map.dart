import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/const/app_colors.dart';
import '../domain/community.dart';
import '../domain/get_voices_map_use_case.dart';
import '../domain/map_outline.dart';

/// Proyección plana suficiente para una región pequeña: acorta la longitud
/// según la latitud media para no deformar los municipios.
class MapProjection {
  final MapOutline outline;
  final Size size;
  const MapProjection(this.outline, this.size);

  static double aspectRatio(MapOutline outline) {
    final latitude = (outline.south + outline.north) / 2 * math.pi / 180;
    return (outline.east - outline.west) *
        math.cos(latitude) /
        (outline.north - outline.south);
  }

  Offset call(double longitude, double latitude) => Offset(
    (longitude - outline.west) / (outline.east - outline.west) * size.width,
    (outline.north - latitude) / (outline.north - outline.south) * size.height,
  );
}

class CommunityMap extends StatelessWidget {
  final VoicesMap map;
  final Region? selected;
  final ValueChanged<Community> onSelected;
  const CommunityMap({
    super.key,
    required this.map,
    required this.selected,
    required this.onSelected,
  });

  static const _target = 48.0;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: AspectRatio(
      aspectRatio: MapProjection.aspectRatio(map.outline),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final project = MapProjection(map.outline, constraints.biggest);
          return Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _OutlinePainter(map.outline, {
                      for (final community in map.communities)
                        if (community.regionId == selected?.id)
                          community.municipalityId,
                    }),
                  ),
                ),
              ),
              for (final community in map.communities)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: project(community.longitude, community.latitude),
                    width: _target,
                    height: _target,
                  ),
                  child: _Marker(
                    key: Key('community-${community.id}'),
                    community: community,
                    hasWords: map.hasWords(community),
                    selected: community.regionId == selected?.id,
                    onTap: () => onSelected(community),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _Marker extends StatelessWidget {
  final Community community;
  final bool hasWords, selected;
  final VoidCallback onTap;
  const _Marker({
    super.key,
    required this.community,
    required this.hasWords,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label:
        '${community.name}, ${hasWords ? 'con palabras' : 'todavía sin palabras'}',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Container(
          width: selected ? 24 : 18,
          height: selected ? 24 : 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasWords ? AppColors.primaryPurple : Colors.white,
            border: Border.all(
              color: hasWords ? Colors.white : AppColors.primaryPurple,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 5),
            ],
          ),
        ),
      ),
    ),
  );
}

class _OutlinePainter extends CustomPainter {
  final MapOutline outline;
  final Set<String> highlighted;
  _OutlinePainter(this.outline, this.highlighted);

  @override
  void paint(Canvas canvas, Size size) {
    final project = MapProjection(outline, size);
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.blueSoft);
    final border = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    for (final municipality in outline.municipalities) {
      final path = Path()..fillType = PathFillType.evenOdd;
      for (final ring in municipality.rings) {
        path.addPolygon([
          for (final point in ring) project(point.longitude, point.latitude),
        ], true);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = highlighted.contains(municipality.id)
              ? const Color(0xFFD3C3EA)
              : AppColors.greenSoft,
      );
      canvas.drawPath(path, border);
    }
    for (final municipality in outline.municipalities) {
      final label = municipality.label;
      if (label == null) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: municipality.name,
          style: const TextStyle(fontSize: 11, color: Color(0xFF4C654D)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        project(label.longitude, label.latitude) -
            Offset(painter.width / 2, painter.height / 2),
      );
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _OutlinePainter old) =>
      old.outline != outline || !setEquals(old.highlighted, highlighted);
}
