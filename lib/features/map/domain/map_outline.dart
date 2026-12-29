typedef GeoPoint = ({double longitude, double latitude});

class Municipality {
  final String id, name;
  final List<List<GeoPoint>> rings;

  /// Presente solo en los municipios que se rotulan como referencia.
  final GeoPoint? label;
  const Municipality({
    required this.id,
    required this.name,
    required this.rings,
    this.label,
  });
}

/// Contornos municipales de referencia. No representan fronteras lingüísticas.
class MapOutline {
  final double west, south, east, north;
  final String source;
  final List<Municipality> municipalities;
  const MapOutline({
    required this.west,
    required this.south,
    required this.east,
    required this.north,
    required this.source,
    required this.municipalities,
  });
}
