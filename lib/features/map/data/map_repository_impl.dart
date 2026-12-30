import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqlite_api.dart';
import '../../dictionary/data/data_sources/word_query.dart';
import '../../dictionary/domain/entities/word.dart';
import '../domain/community.dart';
import '../domain/map_outline.dart';
import '../domain/map_repository.dart';

class MapRepositoryImpl implements MapRepository {
  final Database db;
  final AssetBundle bundle;
  MapRepositoryImpl(this.db, this.bundle);

  MapOutline? _outline;

  /// Se interpreta una sola vez y fuera del hilo de la interfaz: hacerlo al
  /// abrir el mapa detendría la animación de entrada.
  @override
  Future<MapOutline> getOutline() async {
    final cached = _outline;
    if (cached != null) return cached;
    final text = await bundle.loadString('assets/map/outline.json');
    final MapOutline outline = await compute(parseMapOutline, text);
    _outline = outline;
    return outline;
  }

  @override
  Future<List<Region>> getRegions() async => [
    for (final row in await db.query('regions', orderBy: 'position ASC'))
      Region(id: row['id'] as String, name: row['name'] as String),
  ];

  @override
  Future<List<Community>> getCommunities() async => [
    for (final row in await db.query('communities', orderBy: 'name ASC'))
      Community(
        id: row['id'] as String,
        name: row['name'] as String,
        municipality: row['municipality'] as String,
        regionId: row['region_id'] as String?,
        latitude: (row['latitude'] as num).toDouble(),
        longitude: (row['longitude'] as num).toDouble(),
      ),
  ];

  @override
  Future<List<Word>> getCommunityWords({String? conceptId}) => queryWords(
    db,
    clause:
        'WHERE w.id IN (SELECT word_id FROM testimonies '
        'WHERE community_id IS NOT NULL)'
        '${conceptId == null ? '' : ' AND w.concept_id = ?'}',
    args: [?conceptId],
  );

  @override
  Future<String?> getMeaning(String conceptId) async {
    final rows = await db.query(
      'concepts',
      columns: ['meaning_es'],
      where: 'id = ?',
      whereArgs: [conceptId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['meaning_es'] as String;
  }
}

/// El archivo guarda enteros de una cuadrícula para ocupar menos espacio.
MapOutline parseMapOutline(String text) {
  final data = jsonDecode(text) as Map<String, dynamic>;
  final grid = (data['grid'] as num).toDouble();
  final bounds = (data['bounds'] as List).cast<num>();
  GeoPoint point(num x, num y) =>
      (longitude: x.toDouble(), latitude: y.toDouble());
  return MapOutline(
    west: bounds[0].toDouble(),
    south: bounds[1].toDouble(),
    east: bounds[2].toDouble(),
    north: bounds[3].toDouble(),
    source: data['source'] as String,
    municipalities: [
      for (final item in data['municipalities'] as List)
        Municipality(
          id: item['id'] as String,
          name: item['name'] as String,
          label: item['label'] == null
              ? null
              : point(item['label'][0] as num, item['label'][1] as num),
          rings: [
            for (final ring in item['rings'] as List)
              [
                for (var i = 0; i + 1 < ring.length; i += 2)
                  point((ring[i] as num) * grid, (ring[i + 1] as num) * grid),
              ],
          ],
        ),
    ],
  );
}
