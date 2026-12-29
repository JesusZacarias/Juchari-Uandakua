class Community {
  /// Clave de localidad de INEGI: estado (2), municipio (3) y localidad (4).
  final String id;
  final String name, municipality;
  final String? region;
  final double latitude, longitude;
  const Community({
    required this.id,
    required this.name,
    required this.municipality,
    this.region,
    required this.latitude,
    required this.longitude,
  });

  String get municipalityId => id.length >= 5 ? id.substring(0, 5) : id;
}
