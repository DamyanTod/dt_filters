part of 'dt_filter_category.dart';

/// Where a value is stored: the filter class and how many filters of that
/// class come before it in [DTFilterCategory.generateChildren].
typedef _Slot = (Type, int);

/// Immutable values of the filters of a category, one per filter of
/// [DTFilterCategory.generateChildren].
///
/// A missing value means the filter has its default value. Read and write
/// values through the category, see [DTFilterCategory.valueOf] and
/// [DTFilterCategory.withValue].
final class DTFilterValues {
  const DTFilterValues() : _values = const {};

  const DTFilterValues._(this._values);

  final Map<_Slot, Object> _values;

  bool get isEmpty => _values.isEmpty;

  Object? _get(_Slot slot) => _values[slot];

  /// Returns new values where [slot] holds [value], or nothing when null.
  DTFilterValues _set(_Slot slot, Object? value) {
    final values = {..._values}..remove(slot);
    if (value != null) values[slot] = value;
    return DTFilterValues._(Map.unmodifiable(values));
  }

  /// Equal when both hold equal values for the same filters. Sets are
  /// compared by content.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DTFilterValues &&
          other._values.length == _values.length &&
          _values.entries.every(
            (entry) => switch (other._values[entry.key]) {
              final otherValue? => _valueEquals(entry.value, otherValue),
              null => false,
            },
          );

  @override
  int get hashCode => Object.hashAllUnordered([
    for (final MapEntry(:key, :value) in _values.entries)
      Object.hash(key, _valueHash(value)),
  ]);

  static bool _valueEquals(Object a, Object b) => switch ((a, b)) {
    (final Set<Object?> a, final Set<Object?> b) =>
      a.length == b.length && a.containsAll(b),
    _ => a == b,
  };

  static int _valueHash(Object value) => switch (value) {
    final Set<Object?> set => Object.hashAllUnordered(set),
    _ => value.hashCode,
  };

  @override
  String toString() {
    final entries = [
      for (final MapEntry(key: (type, occurrence), :value) in _values.entries)
        '${occurrence == 0 ? '$type' : '$type#$occurrence'}: $value',
    ];
    return 'DTFilterValues(${entries.join(', ')})';
  }
}
