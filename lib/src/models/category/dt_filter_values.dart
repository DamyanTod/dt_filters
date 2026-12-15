/// Identifies one filter value of type [V] inside [DTFilterValues].
///
/// Declare keys as `const` so every use refers to the same instance, e.g.
/// `const foodTypes = DTFilterKey<Set<FoodType>>('foodTypes');`.
///
/// Every filter of a category needs its own key. Dart makes `const` keys with
/// the same type and [name] one instance, so use a unique [name] within a
/// category. A filter class listed several times in one category must take
/// its key as a constructor parameter.
final class DTFilterKey<V extends Object> {
  const DTFilterKey(this.name);

  /// Two keys are equal when they are identical. Const keys with the same
  /// type and name are identical.
  final String name;

  @override
  String toString() => 'DTFilterKey<$V>($name)';
}

/// Immutable values of the filters of a category, stored by [DTFilterKey].
///
/// A missing value means the filter has its default value.
final class DTFilterValues {
  const DTFilterValues() : _values = const {};

  const DTFilterValues._(this._values);

  final Map<DTFilterKey<Object>, Object> _values;

  bool get isEmpty => _values.isEmpty;

  /// Value stored for [key], null when nothing is stored.
  V? get<V extends Object>(DTFilterKey<V> key) => switch (_values[key]) {
    final V value => value,
    _ => null,
  };

  /// Returns new values where [key] holds [value], or nothing when null.
  DTFilterValues set<V extends Object>(DTFilterKey<V> key, V? value) {
    final values = {..._values}..remove(key);
    if (value != null) values[key] = value;
    return DTFilterValues._(Map.unmodifiable(values));
  }

  /// Equal when both hold equal values under the same keys. Sets are compared
  /// by content.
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
  String toString() =>
      'DTFilterValues(${[for (final MapEntry(:key, :value) in _values.entries) '${key.name}: $value'].join(', ')})';
}
