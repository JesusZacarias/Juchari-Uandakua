class Region {
  final String id, name;
  const Region({required this.id, required this.name});
}

class Community {
  /// Clave de localidad de INEGI: estado (2), municipio (3) y localidad (4).
  final String id;
  final String name, municipality;
  final String? regionId;
  final double latitude, longitude;
  const Community({
    required this.id,
    required this.name,
    required this.municipality,
    this.regionId,
    required this.latitude,
    required this.longitude,
  });

  String get municipalityId => id.length >= 5 ? id.substring(0, 5) : id;
}
