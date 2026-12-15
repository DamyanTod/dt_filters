import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';

/// Text field of a [DTFilterSearchType], kept in sync with the store.
///
/// Extend it with a [DTSearchTextFieldState] subclass to change its look,
/// see [DTSearchTextFieldFactory].
class DTSearchTextField extends StatefulWidget {
  const DTSearchTextField({
    super.key,
    required this.searchType,
    required this.category,
  });

  final DTFilterSearchType searchType;
  final DTFilterCategory category;

  @override
  State<DTSearchTextField> createState() => DTSearchTextFieldState();
}

class DTSearchTextFieldState extends State<DTSearchTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: _stored(),
  );
  final FocusNode _focusNode = FocusNode();

  /// Controller of the text, kept in sync with the store.
  @protected
  TextEditingController get controller => _controller;

  /// Focus of the field, removed by a tap outside of it to hide the keyboard.
  @protected
  FocusNode get focusNode => _focusNode;

  @override
  void initState() {
    super.initState();
    DTFilters.changes.addListener(_syncWithStore);
  }

  @override
  void dispose() {
    DTFilters.changes.removeListener(_syncWithStore);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _stored() => widget.searchType.selected(widget.category);

  /// Keeps the text in sync when the store changes elsewhere (e.g. reset).
  void _syncWithStore() {
    final stored = _stored();
    if (_controller.text != stored) _controller.text = stored;
  }

  /// Stores [text] as the value of the filter.
  @protected
  void onChanged(String text) =>
      widget.searchType.updateSelected(widget.category, text);

  /// Hides the keyboard, mobile platforms keep the focus by default.
  @protected
  void onTapOutside(PointerDownEvent event) => _focusNode.unfocus();

  @override
  Widget build(BuildContext context) {
    final localizations = DTFiltersLocalizations.of(context);
    return TextFormField(
      controller: _controller,
      focusNode: _focusNode,
      onChanged: onChanged,
      onTapOutside: onTapOutside,
      style: Theme.of(context).textTheme.titleMedium,
      keyboardType: .text,
      decoration: InputDecoration(
        hintText: widget.searchType.hint(localizations),
        labelText: widget.searchType.title(localizations),
        labelStyle: const TextStyle(fontSize: 14),
        suffixIcon: InkWell(
          onTap: () {
            _controller.clear();
            onChanged('');
          },
          child: const SizedBox(
            width: 18,
            height: 18,
            child: Center(child: Icon(Icons.clear, size: 18)),
          ),
        ),
      ),
    );
  }
}
