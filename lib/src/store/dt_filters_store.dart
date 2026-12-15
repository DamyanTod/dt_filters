import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:dt_filters/src/store/dt_filters_reducer.dart';
import 'package:dt_filters/src/store/dt_filters_state.dart';

/// Store abstraction used by the filters to read and update [DTFiltersState].
///
/// Implement it to plug the filters into any state management solution
/// (e.g. redux), or use [DTDefaultFiltersStore] for a standalone setup.
abstract interface class DTFiltersStore {
  DTFiltersState get state;

  void dispatch(Object action);
}

/// Standalone in-memory store which applies [filtersReducer] on dispatch.
class DTDefaultFiltersStore implements DTFiltersStore {
  DTDefaultFiltersStore([DTFiltersState? initialState])
    : _state = initialState ?? DTFiltersState();

  DTFiltersState _state;

  @override
  DTFiltersState get state => _state;

  @override
  void dispatch(Object action) => _state = filtersReducer(_state, action);
}

/// Store backed by callbacks, handy for bridging an external store.
class DTCallbackFiltersStore implements DTFiltersStore {
  DTCallbackFiltersStore({
    required DTFiltersState Function() state,
    required void Function(Object action) dispatch,
  }) : _state = state,
       _dispatch = dispatch;

  final DTFiltersState Function() _state;
  final void Function(Object action) _dispatch;

  @override
  DTFiltersState get state => _state();

  @override
  void dispatch(Object action) => _dispatch(action);
}

/// Entry point used to configure the filters package.
abstract final class DTFilters {
  static final _changes = _FiltersChangeNotifier();
  static DTFiltersStore _store = _NotifyingFiltersStore(
    DTDefaultFiltersStore(),
    _changes,
  );

  static GetIt _locator = GetIt.instance;

  static DTFiltersStore get store => _store;

  /// Notifies listeners after an action dispatched to [store] changed the
  /// state, or when [notifyChanged] is called.
  static Listenable get changes => _changes;

  /// Locator of the widget factories of `DTFiltersWidgets`, defaults to
  /// [GetIt.instance].
  static GetIt get locator => _locator;

  /// Replace the store used by all the filters, and the [locator] when given.
  static void configure(DTFiltersStore store, {GetIt? locator}) {
    _store = _NotifyingFiltersStore(store, _changes);
    if (locator != null) _locator = locator;
  }

  /// Notifies [changes] listeners, so the filter widgets rebuild.
  ///
  /// Call it when the filters state changes outside of [store], e.g. from
  /// the change stream of your own store when filter actions are dispatched
  /// to it directly, or when it applies actions asynchronously.
  static void notifyChanged() => _changes.notify();
}

class _FiltersChangeNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _NotifyingFiltersStore implements DTFiltersStore {
  _NotifyingFiltersStore(this._inner, this._changes);

  final DTFiltersStore _inner;
  final _FiltersChangeNotifier _changes;

  @override
  DTFiltersState get state => _inner.state;

  @override
  void dispatch(Object action) {
    final before = _inner.state;
    _inner.dispatch(action);
    // The state is immutable, the reducer returns it untouched when nothing
    // changed.
    if (!identical(before, _inner.state)) _changes.notify();
  }
}
