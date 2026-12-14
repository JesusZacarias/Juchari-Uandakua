import 'package:flutter/material.dart';

class WordSearch extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String>? onChanged, onSubmitted;
  final Key? fieldKey;
  const WordSearch({
    super.key,
    this.initialValue = '',
    this.onChanged,
    this.onSubmitted,
    this.fieldKey,
  });
  @override
  State<WordSearch> createState() => _WordSearchState();
}

class _WordSearchState extends State<WordSearch> {
  late final TextEditingController _controller;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: widget.fieldKey,
    controller: _controller,
    textInputAction: TextInputAction.search,
    onChanged: (text) {
      setState(() {});
      widget.onChanged?.call(text);
    },
    onSubmitted: widget.onSubmitted,
    decoration: InputDecoration(
      hintText: 'Buscar palabra…',
      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF507D82)),
      suffixIcon: _controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Limpiar búsqueda',
              onPressed: () {
                _controller.clear();
                setState(() {});
                widget.onChanged?.call('');
              },
              icon: const Icon(Icons.close),
            ),
    ),
  );
}
