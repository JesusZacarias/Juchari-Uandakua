/// Une cada palabra con su significado y su comunidad en la forma que lee
/// WordModel. Alias: w = words, c = concepts, m = communities.
const wordSelect =
    'SELECT w.id, w.word_pur, w.phonetic, w.create_at, w.concept_id, '
    'w.audio_asset, w.review_status, '
    'w.community_id, m.name AS community_name, '
    'c.meaning_es AS word_es, c.category_id '
    'FROM words w '
    'INNER JOIN concepts c ON c.id = w.concept_id '
    'LEFT JOIN communities m ON m.id = w.community_id';
