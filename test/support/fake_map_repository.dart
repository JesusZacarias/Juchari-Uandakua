import 'package:juchari_uandakua/features/dictionary/domain/entities/word.dart';
import 'package:juchari_uandakua/features/map/domain/community.dart';
import 'package:juchari_uandakua/features/map/domain/map_outline.dart';
import 'package:juchari_uandakua/features/map/domain/map_repository.dart';

class CommunityTestWord extends Word {
  CommunityTestWord({
    required super.id,
    required super.wordPur,
    required super.testimonies,
    super.conceptId = 'concept-one',
  }) : super(wordEs: 'significado de prueba', categoryId: 'nature');
}

/// Lugares y textos sintéticos: no representan datos lingüísticos.
class FakeMapRepository implements MapRepository {
  bool fail = false;
  List<Community> communities = const [
    Community(
      id: '160010001',
      name: 'Pueblo A',
      municipality: 'Municipio A',
      regionId: 'a',
      latitude: 19.3,
      longitude: -102.4,
    ),
    Community(
      id: '160020001',
      name: 'Pueblo B',
      municipality: 'Municipio B',
      regionId: 'b',
      latitude: 19.7,
      longitude: -101.6,
    ),
  ];
  List<Word> words = [
    CommunityTestWord(
      id: 'a1',
      wordPur: 'texto A',
      testimonies: const [
        Testimony(
          communityId: '160010001',
          communityName: 'Pueblo A',
          regionId: 'a',
          regionName: 'Región A',
        ),
      ],
    ),
  ];

  @override
  Future<MapOutline> getOutline() async {
    if (fail) throw StateError('Fallo de lectura');
    return const MapOutline(
      west: -103,
      south: 19,
      east: -101,
      north: 20,
      source: 'Fuente de prueba',
      municipalities: [
        Municipality(
          id: '16001',
          name: 'Municipio A',
          label: (longitude: -102.5, latitude: 19.5),
          rings: [
            [
              (longitude: -103, latitude: 19),
              (longitude: -102, latitude: 19),
              (longitude: -102, latitude: 20),
              (longitude: -103, latitude: 20),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Future<List<Region>> getRegions() async => const [
    Region(id: 'a', name: 'Región A'),
    Region(id: 'b', name: 'Región B'),
  ];
  @override
  Future<List<Community>> getCommunities() async => communities;
  @override
  Future<List<Word>> getCommunityWords({String? conceptId}) async => words
      .where((word) => conceptId == null || word.conceptId == conceptId)
      .toList();
  @override
  Future<String?> getMeaning(String conceptId) async => 'significado de prueba';
}
