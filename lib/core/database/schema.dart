import 'package:sqflite/sqlite_api.dart';
import '../text/search_text.dart';

const databaseVersion = 3;

/// Tres piezas: un significado (concepts) tiene una o más formas (words), y cada
/// forma tiene testimonios (testimonies): el pueblo, la voz o el libro que la
/// respalda. Si dos pueblos lo dicen igual, es una forma con dos testimonios.
Future<void> createSchema(DatabaseExecutor db) async {
  await createSchemaV2(db);
  await migrateV2ToV3(db);
}

/// Esquema publicado en la versión 2. No se modifica: las bases existentes parten
/// de él.
Future<void> createSchemaV2(DatabaseExecutor db) async {
  await db.execute('''
  CREATE TABLE categories (
    id TEXT PRIMARY KEY,
    name_es TEXT NOT NULL,
    name_pur TEXT NOT NULL,
    description TEXT
  )
  ''');
  await _createV2Tables(db);
}

Future<void> _createV2Tables(DatabaseExecutor db) async {
  // id: clave de localidad de INEGI.
  await db.execute('''
  CREATE TABLE communities (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    municipality TEXT NOT NULL,
    region TEXT,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL
  )
  ''');
  await db.execute('''
  CREATE TABLE sources (
    id TEXT PRIMARY KEY,
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    author TEXT,
    publisher TEXT,
    edition TEXT,
    url TEXT,
    rights_status TEXT NOT NULL
  )
  ''');
  await db.execute('''
  CREATE TABLE concepts (
    id TEXT PRIMARY KEY,
    meaning_es TEXT NOT NULL,
    search_es TEXT NOT NULL,
    category_id TEXT NOT NULL,
    note TEXT,
    FOREIGN KEY (category_id) REFERENCES categories(id)
  )
  ''');
  // community_id es NULL cuando la fuente no dice de qué comunidad es.
  await db.execute('''
  CREATE TABLE words (
    id TEXT PRIMARY KEY,
    concept_id TEXT NOT NULL,
    community_id TEXT,
    word_pur TEXT NOT NULL,
    search_pur TEXT NOT NULL,
    phonetic TEXT,
    audio_asset TEXT,
    source_id TEXT,
    source_page INTEGER,
    review_status TEXT NOT NULL,
    create_at TEXT NOT NULL,
    FOREIGN KEY (concept_id) REFERENCES concepts(id),
    FOREIGN KEY (community_id) REFERENCES communities(id),
    FOREIGN KEY (source_id) REFERENCES sources(id)
  )
  ''');
  await db.execute('CREATE INDEX words_by_concept ON words(concept_id)');
  await db.execute('CREATE INDEX words_by_community ON words(community_id)');
  await db.execute('''
  CREATE TABLE examples (
    id TEXT PRIMARY KEY,
    word_id TEXT NOT NULL,
    example_pur TEXT NOT NULL,
    example_es TEXT NOT NULL,
    FOREIGN KEY (word_id) REFERENCES words(id)
  )
  ''');
  await db.execute('''
  CREATE TABLE favorites (
    word_id TEXT PRIMARY KEY,
    created_at TEXT NOT NULL,
    FOREIGN KEY (word_id) REFERENCES words(id)
  )
  ''');
  await db.execute('''
  CREATE TABLE articles (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    topic TEXT NOT NULL
  )
  ''');
  await db.execute('''
  CREATE TABLE article_sources (
    article_id TEXT NOT NULL,
    source_id TEXT NOT NULL,
    source_page INTEGER,
    PRIMARY KEY (article_id, source_id),
    FOREIGN KEY (article_id) REFERENCES articles(id),
    FOREIGN KEY (source_id) REFERENCES sources(id)
  )
  ''');
}

/// sqflite ejecuta la migración completa en una transacción.
Future<void> migrateV1ToV2(Database db) async {
  final words = await db.query('words');
  final examples = await db.query('examples');
  final favorites = await db.query('favorites');
  // Primero las tablas hijas: con claves foráneas activas no se puede eliminar
  // una tabla que todavía tiene referencias.
  for (final table in ['favorites', 'examples', 'words']) {
    await db.execute('DROP TABLE $table');
  }
  await _createV2Tables(db);
  for (final word in words) {
    final conceptId = 'concept-${word['id']}';
    final meaning = word['word_es'] as String;
    final spelling = word['word_pur'] as String;
    await db.insert('concepts', {
      'id': conceptId,
      'meaning_es': meaning,
      'search_es': normalizeForSearch(meaning),
      'category_id': word['category_id'],
    });
    await db.insert('words', {
      'id': word['id'],
      'concept_id': conceptId,
      'word_pur': spelling,
      'search_pur': normalizeForSearch(spelling),
      'phonetic': word['phonetic'],
      'review_status': 'pendiente',
      'create_at': word['create_at'],
    });
  }
  for (final example in examples) {
    await db.insert('examples', example);
  }
  for (final favorite in favorites) {
    await db.insert('favorites', favorite);
  }
}

/// Conserva los identificadores de las palabras y, con ellos, los favoritos.
Future<void> migrateV2ToV3(DatabaseExecutor db) async {
  final communities = await db.query('communities');
  final words = await db.query('words');
  final examples = await db.query('examples');
  final favorites = await db.query('favorites');
  for (final table in ['favorites', 'examples', 'words', 'communities']) {
    await db.execute('DROP TABLE $table');
  }
  await db.execute('''
  CREATE TABLE regions (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    position INTEGER NOT NULL
  )
  ''');
  // id: clave de localidad de INEGI.
  await db.execute('''
  CREATE TABLE communities (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    municipality TEXT NOT NULL,
    region_id TEXT,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    FOREIGN KEY (region_id) REFERENCES regions(id)
  )
  ''');
  // origin: purepecha, prestamo o NULL si nadie lo ha confirmado.
  await db.execute('''
  CREATE TABLE words (
    id TEXT PRIMARY KEY,
    concept_id TEXT NOT NULL,
    word_pur TEXT NOT NULL,
    search_pur TEXT NOT NULL,
    phonetic TEXT,
    origin TEXT,
    create_at TEXT NOT NULL,
    FOREIGN KEY (concept_id) REFERENCES concepts(id)
  )
  ''');
  // community_id es NULL cuando la fuente no dice de qué comunidad es.
  await db.execute('''
  CREATE TABLE testimonies (
    id TEXT PRIMARY KEY,
    word_id TEXT NOT NULL,
    community_id TEXT,
    audio_asset TEXT,
    source_id TEXT,
    source_page INTEGER,
    review_status TEXT NOT NULL,
    FOREIGN KEY (word_id) REFERENCES words(id),
    FOREIGN KEY (community_id) REFERENCES communities(id),
    FOREIGN KEY (source_id) REFERENCES sources(id)
  )
  ''');
  await db.execute('CREATE INDEX words_by_concept ON words(concept_id)');
  await db.execute('CREATE INDEX testimonies_by_word ON testimonies(word_id)');
  await db.execute(
    'CREATE INDEX testimonies_by_community ON testimonies(community_id)',
  );
  await db.execute('''
  CREATE TABLE examples (
    id TEXT PRIMARY KEY,
    word_id TEXT NOT NULL,
    example_pur TEXT NOT NULL,
    example_es TEXT NOT NULL,
    FOREIGN KEY (word_id) REFERENCES words(id)
  )
  ''');
  await db.execute('''
  CREATE TABLE favorites (
    word_id TEXT PRIMARY KEY,
    created_at TEXT NOT NULL,
    FOREIGN KEY (word_id) REFERENCES words(id)
  )
  ''');
  // La región se vuelve a asignar al cargar el catálogo.
  for (final community in communities) {
    await db.insert('communities', {...community}..remove('region'));
  }
  for (final word in words) {
    await db.insert('words', {
      for (final key in [
        'id',
        'concept_id',
        'word_pur',
        'search_pur',
        'phonetic',
        'create_at', //
      ])
        key: word[key],
    });
    await db.insert('testimonies', {
      'id': word['id'],
      'word_id': word['id'],
      for (final key in [
        'community_id', 'audio_asset', 'source_id', 'source_page', //
        'review_status',
      ])
        key: word[key],
    });
  }
  for (final example in examples) {
    await db.insert('examples', example);
  }
  for (final favorite in favorites) {
    await db.insert('favorites', favorite);
  }
}
