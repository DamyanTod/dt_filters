/// Identifies one filter value of type [V] inside [DTFilterValues].
///
/// Declare keys as `const` so every use refers to the same instance, e.g.
/// `const foodTypes = DTFilterKey<Set<FoodType>>('foodTypes');`.
final class DTFilterKey<V extends Object> {
  const DTFilterKey(this.name);

  /// Used in [toString] only, two keys are equal when they are identical.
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

  @override
  String toString() =>
      'DTFilterValues(${[for (final MapEntry(:key, :value) in _values.entries) '${key.name}: $value'].join(', ')})';
}
