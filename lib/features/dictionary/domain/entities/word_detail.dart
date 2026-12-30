import 'word.dart';
import 'category.dart';
import 'example.dart';

class WordDetail {
  final Word word;
  final Category? category;
  final List<Example> examples;

  /// Otras maneras de decir lo mismo. Ninguna es la única correcta.
  final List<Word> otherForms;
  WordDetail(
    this.word,
    this.category,
    List<Example> examples, {
    List<Word> otherForms = const [],
  }) : examples = List.unmodifiable(examples),
       otherForms = List.unmodifiable(otherForms);
}
