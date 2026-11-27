// ignore_for_file: camel_case_types

import 'dart:async';

import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/stdlib/core.dart';

/// Wrapper for [Future]
class $Future<T> implements Future<T>, $Instance {
  /// Configure [$Future] for runtime in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFunc(
      'dart:core',
      'Future.delayed',
      const _$Future_delayed().call,
    );
    runtime.registerBridgeFunc(
      'dart:core',
      'Future.value',
      const $Function(_value).call,
    );
    runtime.registerBridgeFunc(
      'dart:core',
      'Future.error',
      const $Function(_error).call,
    );
    runtime.registerBridgeFunc(
      'dart:core',
      'Future.sync',
      const $Function(_sync).call,
    );
    runtime.registerBridgeFunc(
      'dart:core',
      'Future.wait',
      const $Function(_wait).call,
    );
  }

  static $Value? _value(Runtime runtime, $Value? target, List<$Value?> args) {
    final v = args[0];
    return $Future.wrap(Future<$Value?>.value(v));
  }

  static $Value? _error(Runtime runtime, $Value? target, List<$Value?> args) {
    final e = args[0];
    return $Future.wrap(
      Future.error(e is $Value ? e.$reified : (e ?? 'error')),
    );
  }

  static $Value? _sync(Runtime runtime, $Value? target, List<$Value?> args) {
    final f = args[0] as EvalCallable;
    return $Future.wrap(
      Future.sync(() {
        final r = f.call(runtime, null, []);
        return r is $Future ? r.$value : r;
      }),
    );
  }

  static $Value? _wait(Runtime runtime, $Value? target, List<$Value?> args) {
    final futures = <Future>[
      for (final f in args[0]!.$value as Iterable)
        f is $Future ? f.$value : Future.value(f),
    ];
    return $Future.wrap(
      Future.wait(futures).then((results) => $List.wrap(<$Value?>[...results])),
    );
  }

  static const $declaration = BridgeClassDef(
    BridgeClassType(BridgeTypeRef(CoreTypes.future), isAbstract: true),
    constructors: {
      'delayed': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'duration',
              BridgeTypeAnnotation($Duration.$type),
              false,
            ),
            BridgeParameter(
              'computation',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.function),
                nullable: true,
              ),
              true,
            ),
          ],
          namedParams: [],
        ),
      ),
      'value': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'value',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.dynamic),
                nullable: true,
              ),
              true,
            ),
          ],
          namedParams: [],
        ),
        isFactory: true,
      ),
      'error': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'error',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.object)),
              false,
            ),
          ],
          namedParams: [],
        ),
        isFactory: true,
      ),
      'sync': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'computation',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function)),
              false,
            ),
          ],
          namedParams: [],
        ),
        isFactory: true,
      ),
    },
    methods: {
      'wait': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'futures',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.iterable)),
              false,
            ),
          ],
          namedParams: [],
        ),
        isStatic: true,
      ),
      'then': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'onValue',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function)),
              false,
            ),
          ],
          namedParams: [],
        ),
      ),
      'catchError': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'onError',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function)),
              false,
            ),
          ],
          namedParams: [],
        ),
      ),
      'whenComplete': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.future)),
          params: [
            BridgeParameter(
              'action',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.function)),
              false,
            ),
          ],
          namedParams: [],
        ),
      ),
    },
    getters: {},
    setters: {},
    fields: {},
    wrap: true,
  );

  $Future.wrap(this.$value) : _superclass = $Object($value);

  @override
  final Future<T> $value;

  @override
  Future get $reified =>
      $value.then((value) => value is $Value ? value.$value : value);

  final $Instance _superclass;

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'then':
        return __then;
      case 'catchError':
        return __catchError;
      case 'whenComplete':
        return __whenComplete;
      default:
        return _superclass.$getProperty(runtime, identifier);
    }
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {}

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType(CoreTypes.future);

  @override
  Stream<T> asStream() => $value.asStream();

  @override
  Future<T> catchError(Function onError, {bool Function(Object error)? test}) =>
      $value.catchError(onError, test: test);

  static const $Function __catchError = $Function(_catchError);

  static $Value? _catchError(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final $t = target as $Future;
    final onError = args[0] as EvalFunction;
    return $Future.wrap(
      $t.$value.catchError(
        (Object e) => onError.call(runtime, target, [runtime.wrap(e)]),
      ),
    );
  }

  static const $Function __whenComplete = $Function(_whenComplete);

  static $Value? _whenComplete(
    Runtime runtime,
    $Value? target,
    List<$Value?> args,
  ) {
    final $t = target as $Future;
    final action = args[0] as EvalFunction;
    return $Future.wrap(
      $t.$value.whenComplete(() {
        action.call(runtime, target, []);
      }),
    );
  }

  static const $Function __then = $Function(_then);

  static $Value? _then(Runtime runtime, $Value? target, List<$Value?> args) {
    final $t = target as $Future;
    final $then = args[0] as EvalFunction;
    final $result = ($t.$value).then(
      (value) => $then.call(runtime, target, [runtime.wrap(value)]),
    );
    return $Future.wrap($result);
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(T value) onValue, {
    Function? onError,
  }) => $value.then(onValue, onError: onError);

  @override
  Future<T> timeout(Duration timeLimit, {FutureOr<T> Function()? onTimeout}) =>
      $value.timeout(timeLimit, onTimeout: onTimeout);

  @override
  Future<T> whenComplete(FutureOr<void> Function() action) =>
      $value.whenComplete(action);
}

class _$Future_delayed implements EvalCallable {
  const _$Future_delayed();

  @override
  $Value? call(Runtime runtime, $Value? target, List<$Value?> args) {
    final computation = args.length > 1 ? args[1] as EvalCallable? : null;
    if (computation == null) {
      return $Future.wrap(Future.delayed(args[0]!.$value));
    }
    return $Future.wrap(
      Future.delayed(args[0]!.$value, () {
        final r = computation.call(runtime, null, []);
        return r is $Future ? r.$value : r;
      }),
    );
  }
}
