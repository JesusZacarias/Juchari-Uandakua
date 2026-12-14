import 'word.dart';
import 'category.dart';
import 'example.dart';

class WordDetail {
  final Word word;
  final Category? category;
  final List<Example> examples;
  WordDetail(this.word, this.category, List<Example> examples)
    : examples = List.unmodifiable(examples);
}
