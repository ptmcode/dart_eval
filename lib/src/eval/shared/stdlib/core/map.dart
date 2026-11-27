part of 'collection.dart';

/// dart_eval bimodal wrapper for [Map]
class $Map<K, V> implements Map<K, V>, $Instance {
  /// Wrap a [Map] in a [$Map]
  $Map.wrap(this.$value);

  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFunc('dart:core', 'Map.from', __$Map$from.call);
    runtime.registerBridgeFunc(
      'dart:core',
      'Map.fromEntries',
      const $Function(_$Map$fromEntries).call,
    );
    runtime.registerBridgeFunc(
      'dart:core',
      'Map.fromIterable',
      const $Function(_$Map$fromIterable).call,
    );
  }

  static const $type = BridgeTypeRef(CoreTypes.map);

  static const $declaration = BridgeClassDef(
    BridgeClassType(
      BridgeTypeRef(CoreTypes.map),
      generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
    ),
    constructors: {
      'from': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'other',
              BridgeTypeAnnotation($type, nullable: false),
              false,
            ),
          ],
          generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
        ),
        isFactory: true,
      ),
      'fromEntries': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'entries',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
              false,
            ),
          ],
          generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
        ),
        isFactory: true,
      ),
      'fromIterable': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'iterable',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.function, []),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'value',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.function, []),
                nullable: true,
              ),
              true,
            ),
          ],
          generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
        ),
        isFactory: true,
      ),
    },
    methods: {
      '[]': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
        ),
        isStatic: false,
      ),
      '[]=': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
              false,
            ),
            BridgeParameter(
              'value',
              BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
        ),
        isStatic: false,
      ),
      'length': BridgeMethodDef(
        BridgeFunctionDef(
          params: [],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
        ),
        isStatic: false,
      ),
      'cast': BridgeMethodDef(
        BridgeFunctionDef(
          generics: {'RK': BridgeGenericParam(), 'RV': BridgeGenericParam()},
          params: [],
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.map, [
              BridgeTypeAnnotation(BridgeTypeRef.ref('RK')),
              BridgeTypeAnnotation(BridgeTypeRef.ref('RV')),
            ]),
          ),
        ),
        isStatic: false,
      ),
      'addAll': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'other',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
                  BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
                ]),
              ),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'containsKey': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.object),
                nullable: true,
              ),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.bool)),
        ),
        isStatic: false,
      ),
      'remove': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.object),
                nullable: true,
              ),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
        ),
        isStatic: false,
      ),
      'clear': BridgeMethodDef(
        BridgeFunctionDef(
          params: [],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'containsValue': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'value',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.object),
                nullable: true,
              ),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.bool)),
        ),
        isStatic: false,
      ),
      'putIfAbsent': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
              false,
            ),
            BridgeParameter(
              'ifAbsent',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
        ),
        isStatic: false,
      ),
      'forEach': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'action',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'removeWhere': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'test',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'updateAll': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'update',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'map': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'convert',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.map)),
        ),
        isStatic: false,
      ),
      'addEntries': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'newEntries',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
              false,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.voidType)),
        ),
        isStatic: false,
      ),
      'update': BridgeMethodDef(
        BridgeFunctionDef(
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
              false,
            ),
            BridgeParameter(
              'update',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function, [])),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'ifAbsent',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.function, []),
                nullable: true,
              ),
              true,
            ),
          ],
          returns: BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
        ),
        isStatic: false,
      ),
    },
    getters: {
      'keys': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
        ),
      ),
      'values': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
        ),
      ),
      'entries': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
        ),
      ),
      'isEmpty': BridgeMethodDef(
        BridgeFunctionDef(
          params: [],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.bool)),
        ),
        isStatic: false,
      ),
      'isNotEmpty': BridgeMethodDef(
        BridgeFunctionDef(
          params: [],
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.bool)),
        ),
        isStatic: false,
      ),
    },
    setters: {},
    fields: {},
    wrap: true,
  );

  static const __$Map$from = $Function(_$Map$from);
  static $Value? _$Map$from(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final other = args[0]?.$value as Map;

    return $Map.wrap(Map.from(other));
  }

  static $Value? _$Map$fromEntries(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final result = <Object?, Object?>{};
    for (final e in args[0]!.$value as Iterable) {
      final entry = e is $Value ? e.$value : e;
      result[(entry as MapEntry).key] = entry.value;
    }
    return $Map.wrap(result);
  }

  static $Value? _$Map$fromIterable(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final key = args[1] as EvalCallable?;
    final value = args[2] as EvalCallable?;
    final result = <Object?, Object?>{};
    for (final e in args[0]!.$value as Iterable) {
      result[key == null ? e : key.call(runtime, null, [e as $Value?])] =
          value == null ? e : value.call(runtime, null, [e as $Value?]);
    }
    return $Map.wrap(result);
  }

  @override
  final Map<K, V> $value;

  late final $Instance _superclass = $Object($value);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case '[]':
        return __indexGet;
      case '[]=':
        return __indexSet;
      case 'addAll':
        return __addAll;
      case 'cast':
        return __cast;
      case 'length':
        return $int($value.length);
      case 'containsKey':
        return __containsKey;
      case 'remove':
        return __remove;
      case 'clear':
        return __clear;
      case 'containsValue':
        return __containsValue;
      case 'putIfAbsent':
        return __putIfAbsent;
      case 'forEach':
        return __forEach;
      case 'removeWhere':
        return __removeWhere;
      case 'updateAll':
        return __updateAll;
      case 'map':
        return __map;
      case 'addEntries':
        return __addEntries;
      case 'update':
        return __update;
      case 'entries':
        return $Iterable.wrap(entries.map((e) => $MapEntry.wrap(e)));
      case 'isEmpty':
        return $bool($value.isEmpty);
      case 'keys':
        return $Iterable.wrap(keys);
      case 'values':
        return $Iterable.wrap(values);
      case 'isNotEmpty':
        return $bool($value.isNotEmpty);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }

  static const $Function __indexGet = $Function(_indexGet);

  static $Value? _indexGet(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final idx = args[0]!;
    final map = target!.$value as Map;
    return map[idx];
  }

  static const $Function __indexSet = $Function(_indexSet);

  static $Value? _indexSet(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final idx = args[0]!;
    final value = args[1]!;
    return (target!.$value as Map)[idx] = value;
  }

  static const $Function __addAll = $Function(_addAll);

  static $Value? _addAll(Runtime runtime, $Value? target, List<$Value?> args) {
    final other = args[0]!;
    (target!.$value as Map).addAll(other.$value);
    return null;
  }

  static const $Function __cast = $Function(_cast);

  static $Value? _cast(Runtime runtime, $Value? target, List<$Value?> args) {
    return target;
  }

  static const $Function __containsKey = $Function(_containsKey);

  static $Value? _containsKey(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    return $bool((target!.$value as Map).containsKey(args[0]));
  }

  static const $Function __clear = $Function(_clear);
  static $Value? _clear(Runtime runtime, $Value? target, List<$Value?> args) {
    (target!.$value as Map).clear();
    return null;
  }

  static const $Function __containsValue = $Function(_containsValue);
  static $Value? _containsValue(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final wanted = args[0];
    return $bool(
      (target!.$value as Map).values.any(
        (v) =>
            v == wanted ||
            (v is $Value && wanted is $Value && v.$value == wanted.$value),
      ),
    );
  }

  static const $Function __putIfAbsent = $Function(_putIfAbsent);
  static $Value? _putIfAbsent(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final map = target!.$value as Map;
    final ifAbsent = args[1] as EvalCallable;
    return map.putIfAbsent(args[0], () => ifAbsent.call(runtime, null, [])!);
  }

  static const $Function __forEach = $Function(_forEach);
  static $Value? _forEach(Runtime runtime, $Value? target, List<$Value?> args) {
    final action = args[0] as EvalCallable;
    for (final e in List<MapEntry>.of((target!.$value as Map).entries)) {
      action.call(runtime, null, [e.key as $Value?, e.value as $Value?]);
    }
    return null;
  }

  static const $Function __removeWhere = $Function(_removeWhere);
  static $Value? _removeWhere(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final test = args[0] as EvalCallable;
    (target!.$value as Map).removeWhere(
      (k, v) =>
          test.call(runtime, null, [k as $Value?, v as $Value?])!.$value
              as bool,
    );
    return null;
  }

  static const $Function __updateAll = $Function(_updateAll);
  static $Value? _updateAll(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final update = args[0] as EvalCallable;
    (target!.$value as Map).updateAll(
      (k, v) => update.call(runtime, null, [k as $Value?, v as $Value?])!,
    );
    return null;
  }

  static const $Function __map = $Function(_map);
  static $Value? _map(Runtime runtime, $Value? target, List<$Value?> args) {
    final convert = args[0] as EvalCallable;
    final result = <Object?, Object?>{};
    for (final e in (target!.$value as Map).entries) {
      final entry = convert.call(runtime, null, [
        e.key as $Value?,
        e.value as $Value?,
      ])!;
      final me = entry.$value as MapEntry;
      result[me.key] = me.value;
    }
    return $Map.wrap(result);
  }

  static const $Function __addEntries = $Function(_addEntries);
  static $Value? _addEntries(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final map = target!.$value as Map;
    for (final e in args[0]!.$value as Iterable) {
      final entry = e is $Value ? e.$value : e;
      map[(entry as MapEntry).key] = entry.value;
    }
    return null;
  }

  static const $Function __update = $Function(_update);
  static $Value? _update(Runtime runtime, $Value? target, List<$Value?> args) {
    final map = target!.$value as Map;
    final update = args[1] as EvalCallable;
    final ifAbsent = args[2] as EvalCallable?;
    return map.update(
      args[0],
      (v) => update.call(runtime, null, [v as $Value?])!,
      ifAbsent: ifAbsent == null
          ? null
          : () => ifAbsent.call(runtime, null, [])!,
    );
  }

  static const $Function __remove = $Function(_remove);

  static $Value? _remove(Runtime runtime, $Value? target, List<$Value?> args) {
    return (target!.$value as Map).remove(args[0]);
  }

  @override
  Map get $reified => $value.map(
    (k, v) =>
        MapEntry(k is $Value ? k.$reified : k, v is $Value ? v.$reified : v),
  );

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType(CoreTypes.map);

  @override
  V? operator [](Object? key) {
    return $value[key];
  }

  @override
  void operator []=(K key, V value) {
    $value[key] = value;
  }

  @override
  void addAll(Map<K, V> other) => $value.addAll(other);

  @override
  void addEntries(Iterable<MapEntry<K, V>> newEntries) =>
      $value.addEntries(newEntries);

  @override
  Map<RK, RV> cast<RK, RV>() => $value.cast<RK, RV>();

  @override
  void clear() {
    return $value.clear();
  }

  @override
  bool containsKey(Object? key) {
    return $value.containsKey(key);
  }

  @override
  bool containsValue(Object? value) {
    return $value.containsValue(value);
  }

  @override
  Iterable<MapEntry<K, V>> get entries => $value.entries;

  @override
  void forEach(void Function(K key, V value) action) {
    return $value.forEach(action);
  }

  @override
  bool get isEmpty => $value.isEmpty;

  @override
  bool get isNotEmpty => $value.isNotEmpty;

  @override
  Iterable<K> get keys => $value.keys;

  @override
  int get length => $value.length;

  @override
  Map<K2, V2> map<K2, V2>(MapEntry<K2, V2> Function(K key, V value) convert) {
    return $value.map(convert);
  }

  @override
  V putIfAbsent(K key, V Function() ifAbsent) {
    return $value.putIfAbsent(key, ifAbsent);
  }

  @override
  V? remove(Object? key) => $value.remove(key);

  @override
  void removeWhere(bool Function(K key, V value) test) =>
      $value.removeWhere(test);

  @override
  V update(K key, V Function(V value) update, {V Function()? ifAbsent}) =>
      $value.update(key, update, ifAbsent: ifAbsent);

  @override
  void updateAll(V Function(K key, V value) update) => $value.updateAll(update);

  @override
  Iterable<V> get values => $value.values;
}

/// dart_eval bimodal wrapper for [MapEntry]
class $MapEntry<K, V> implements $Instance {
  /// Wrap a [MapEntry] in a [$MapEntry]
  $MapEntry.wrap(this.$value);

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFunc('dart:core', 'MapEntry.', _$new.call);
  }

  static const $declaration = BridgeClassDef(
    BridgeClassType(
      BridgeTypeRef(CoreTypes.mapEntry),
      generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
    ),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.mapEntry)),
          params: [
            BridgeParameter(
              'key',
              BridgeTypeAnnotation(BridgeTypeRef.ref('K')),
              false,
            ),
            BridgeParameter(
              'value',
              BridgeTypeAnnotation(BridgeTypeRef.ref('V')),
              false,
            ),
          ],
          generics: {'K': BridgeGenericParam(), 'V': BridgeGenericParam()},
        ),
      ),
    },
    getters: {},
    setters: {},
    fields: {
      'key': BridgeFieldDef(BridgeTypeAnnotation(BridgeTypeRef.ref('K'))),
      'value': BridgeFieldDef(BridgeTypeAnnotation(BridgeTypeRef.ref('V'))),
    },
    wrap: true,
  );

  @override
  final MapEntry<K, V> $value;

  late final $Instance _superclass = $Object($value);

  static $Value? _$new(
    final Runtime runtime,
    final $Value? target,
    final List<$Value?> args,
  ) {
    return $MapEntry.wrap(MapEntry(args[0], args[1]));
  }

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'key':
        return $value.key as $Value?;
      case 'value':
        return $value.value as $Value?;
      default:
        return _superclass.$getProperty(runtime, identifier);
    }
  }

  @override
  int $getRuntimeType(Runtime runtime) =>
      runtime.lookupType(CoreTypes.mapEntry);

  @override
  MapEntry<K, V> get $reified => $value;

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    _superclass.$setProperty(runtime, identifier, value);
  }
}
