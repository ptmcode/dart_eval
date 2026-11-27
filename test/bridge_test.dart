import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';
import 'package:dart_eval/stdlib/core.dart' show $Type;
import 'package:dart_eval/src/eval/shared/stdlib/core/base.dart';
import 'package:dart_eval/src/eval/shared/stdlib/core/collection.dart';
import 'package:dart_eval/src/eval/shared/stdlib/core/future.dart';
import 'package:dart_eval/src/eval/shared/stdlib/core/num.dart';
import 'package:test/test.dart';

import 'bridge_lib.dart';

void main() {
  group('Bridge tests', () {
    late Compiler compiler;

    setUp(() {
      compiler = Compiler();
    });

    test('Using a bridge class', () {
      compiler.defineBridgeClasses([$TestClass.$declaration]);

      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            bool main() {
              final test = TestClass(4);
              return test.runTest(5, b: 'hi');
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.',
        $TestClass.$construct,
        isBridge: true,
      );

      expect(runtime.executeLib('package:example/main.dart', 'main'), true);
    });

    test('Using a subclassed bridge class inside the runtime', () {
      compiler.defineBridgeClasses([$TestClass.$declaration]);

      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            class MyTestClass extends TestClass {
              MyTestClass(int someNumber) : super(someNumber);

              @override
              bool runTest(int a, {String b = 'wow'}) {
                return super.runTest(a + 2 + someNumber, b: b);
              }
            }

            bool main() {
              final test = MyTestClass(18);
              return test.runTest(5, b: 'cool');
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.',
        $TestClass.$construct,
        isBridge: true,
      );

      expect(runtime.executeLib('package:example/main.dart', 'main'), true);
    });

    test(
      'Changing a field in the constructor of a subclassed bridge class',
      () {
        compiler.defineBridgeClasses([$TestClass.$declaration]);

        final program = compiler.compile({
          'example': {
            'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            class MyTestClass extends TestClass {
              MyTestClass(int someNumber) : super(someNumber) {
                someNumber = 4;
              }

              @override
              bool runTest(int a, {String b = 'wow'}) {
                return super.runTest(a + 2, b: b);
              }
            }

            bool main() {
              final test = MyTestClass(1);
              // 1 + 2 + (someNumber == 4) = 7 > b.length
              return test.runTest(1, b: '123456');
            }
          ''',
          },
        });

        final runtime = Runtime.ofProgram(program);

        runtime.registerBridgeFunc(
          'package:bridge_lib/bridge_lib.dart',
          'TestClass.',
          $TestClass.$construct,
          isBridge: true,
        );

        expect(runtime.executeLib('package:example/main.dart', 'main'), true);
      },
    );

    test(
      'Tear-off of a method on a subclassed bridge class keeps its receiver',
      () {
        compiler.defineBridgeClasses([$TestClass.$declaration]);

        final program = compiler.compile({
          'example': {
            'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            class MyTestClass extends TestClass {
              MyTestClass(int someNumber) : super(someNumber);
              int n = 3;
              int extra() => n + 4;
            }

            int apply(Function f) => f();

            int main() {
              final test = MyTestClass(18);
              final f = test.extra;
              test.n = 10;
              return f() * 100 + apply(test.extra);
            }
          ''',
          },
        });

        final runtime = Runtime.ofProgram(program);
        runtime.registerBridgeFunc(
          'package:bridge_lib/bridge_lib.dart',
          'TestClass.',
          $TestClass.$construct,
          isBridge: true,
        );

        expect(runtime.executeLib('package:example/main.dart', 'main'), 1414);
      },
    );

    test('Using a subclassed bridge class outside the runtime', () {
      compiler.defineBridgeClasses([$TestClass.$declaration]);

      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            class MyTestClass extends TestClass {
              MyTestClass(int someNumber) : super(someNumber);

              @override
              bool runTest(int a, {String b = 'wow'}) {
                return super.runTest(a + 2, b: b);
              }
            }

            TestClass main() {
              // Was `MyTestClass(0, b: 'hello')`: the constructor has no `b`,
              // which real Dart rejects and the compiler now rejects too.
              final test = MyTestClass(0);
              return test;
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.',
        $TestClass.$construct,
        isBridge: true,
      );

      final res = runtime.executeLib('package:example/main.dart', 'main');

      expect(res is TestClass, true);
      expect((res as TestClass).runTest(4), true);
      expect(res.runTest(2), false);
    });

    test('Using an external static method', () {
      compiler.defineBridgeClasses([$TestClass.$declaration]);

      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            bool main() {
              return TestClass.runStaticTest('Okay');
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.',
        $TestClass.$construct,
        isBridge: true,
      );
      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.runStaticTest',
        $TestClass.$runStaticTest,
      );

      expect(runtime.executeLib('package:example/main.dart', 'main'), false);
    });

    test('Using a bridged enum', () {
      compiler.defineBridgeEnum($TestEnum.$declaration);
      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            TestEnum main() {
              final map = {
                'one': TestEnum.one,
                'two': TestEnum.two,
              };

              return map['two'];
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeEnumValues(
        'package:bridge_lib/bridge_lib.dart',
        'TestEnum',
        $TestEnum.$values,
      );

      expect(
        runtime.executeLib('package:example/main.dart', 'main').$value,
        TestEnum.two,
      );
    });

    test('Passing a map to a function externally', () {
      final program = compiler.compile({
        'example': {
          'main.dart': '''
            int main(Map<String, int> map) {
              return map['hi'];
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      expect(
        runtime.executeLib('package:example/main.dart', 'main', [
          $Map<$String, $int>.wrap({$String('hi'): $int(5)}),
        ]),
        5,
      );
    });

    test('Runtime overrides', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            @RuntimeOverride('#get_list')
            List<int> getList() {
              return [1, 2, 3];
            }
          ''',
        },
      });

      runtime.loadGlobalOverrides();
      expect(runtimeOverride('#get_list'), [1, 2, 3]);
    });

    test('Versioned runtime overrides', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            @RuntimeOverride('#get_list', version: '<1.4.0')
            List<int> getList() {
              return [1, 2, 3];
            }
          ''',
        },
      });

      runtime.loadGlobalOverrides();
      runtimeOverrideVersion = Version.parse('1.3.0');
      expect(runtimeOverride('#get_list'), [1, 2, 3]);

      runtimeOverrideVersion = Version.parse('1.4.0');
      expect(runtimeOverride('#get_list'), null);
    });

    test('Awaiting a callback', () {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            import 'dart:async';

            void main(Function callback) async {
              callback('a');
              await callback('w');
              callback('b');
            }
          ''',
        },
      });

      final callback = $Closure((runtime, target, args) {
        final fn = args[0]!.$value as String;
        switch (fn) {
          case 'a':
            print('a');
            break;
          case 'b':
            print('b');
            break;
          case 'w':
            return $Future.wrap(
              Future.delayed(const Duration(milliseconds: 10), () => 5),
            );
        }
        return null;
      });

      expect(
        () async => (await runtime.executeLib(
          'package:example/main.dart',
          'main',
          [callback],
        )),
        prints('a\nb\n'),
      );
    });

    test('Should catch bridge future error', () async {
      final runtime = compiler.compileWriteAndLoad({
        'example': {
          'main.dart': '''
            import 'dart:async';

            void main(Function callback) async {
              await callback();
            }
          ''',
        },
      });

      bool callbackExecuted = false;
      final callback = $Closure((runtime, target, args) {
        callbackExecuted = true;
        return $Future.wrap(Future.error(Exception('Bridge error')));
      });

      Exception? caughtException;
      try {
        await runtime.executeLib('package:example/main.dart', 'main', [
          callback,
        ]);
        fail('Expected exception was not thrown');
      } catch (e) {
        caughtException = e as Exception;
      }

      // Verify callback was executed
      expect(callbackExecuted, isTrue);

      // Verify correct exception type and message
      expect(caughtException, isA<Exception>());
      expect(caughtException.toString(), contains('Bridge error'));
    });

    test('Void async function in a subclassed bridge class', () async {
      compiler.defineBridgeClasses([$TestClass.$declaration]);

      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:bridge_lib/bridge_lib.dart';

            class MyTestClass extends TestClass {
              MyTestClass(int someNumber) : super(someNumber);

              @override
              Future<void> runAsyncTest(int a) async {
                print('called \$a');
              }
            }

            TestClass main() {
              return MyTestClass(0);
            }
          ''',
        },
      });

      final runtime = Runtime.ofProgram(program);

      runtime.registerBridgeFunc(
        'package:bridge_lib/bridge_lib.dart',
        'TestClass.',
        $TestClass.$construct,
        isBridge: true,
      );

      final res = runtime.executeLib('package:example/main.dart', 'main');

      expect(res is TestClass, true);
      expect(() async => await res.runAsyncTest(1), prints("called 1\n"));
    });
  });

  group('Bridge extensions', () {
    const lib = 'package:fake_get/fake_get.dart';
    final stringType = BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string));
    final intType = BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int));

    // A GetX-like `obs` on int, String and List, plus a method with an
    // argument, implemented natively.
    void define(Compiler compiler) {
      compiler
        ..defineBridgeExtension(
          BridgeExtensionDef(
            lib,
            BridgeTypeRef(CoreTypes.int),
            getters: {'obs': stringType},
            methods: {
              'plus': BridgeFunctionDef(
                returns: intType,
                params: [BridgeParameter('other', intType, false)],
              ),
              // A member the receiver type has itself: the type wins.
              'isEven': BridgeFunctionDef(returns: stringType),
            },
          ),
        )
        ..defineBridgeExtension(
          BridgeExtensionDef(
            lib,
            BridgeTypeRef(CoreTypes.string),
            getters: {'obs': stringType},
          ),
        )
        ..defineBridgeExtension(
          BridgeExtensionDef(
            lib,
            BridgeTypeRef(CoreTypes.list),
            getters: {'obs': stringType},
          ),
        );
    }

    void register(Runtime runtime) {
      runtime
        ..registerBridgeFunc(
          lib,
          BridgeExtensionDef.functionName(CoreTypes.int, 'obs', getter: true),
          (rt, target, args) => $String('int:${args[0]!.$value}'),
        )
        ..registerBridgeFunc(
          lib,
          BridgeExtensionDef.functionName(CoreTypes.int, 'plus'),
          (rt, target, args) =>
              $int((args[0]!.$value as int) + (args[1]!.$value as int)),
        )
        ..registerBridgeFunc(
          lib,
          BridgeExtensionDef.functionName(CoreTypes.int, 'isEven'),
          (rt, target, args) => $String('bridge'),
        )
        ..registerBridgeFunc(
          lib,
          BridgeExtensionDef.functionName(
            CoreTypes.string,
            'obs',
            getter: true,
          ),
          (rt, target, args) => $String('str:${args[0]!.$value}'),
        )
        ..registerBridgeFunc(
          lib,
          BridgeExtensionDef.functionName(CoreTypes.list, 'obs', getter: true),
          (rt, target, args) =>
              $String('list:${(args[0]!.$reified as List).length}'),
        );
    }

    Object? plain(Object? v) => v is $Value
        ? plain(v.$reified)
        : v is List
        ? [for (final e in v) plain(e)]
        : v;

    const source = '''
      import 'package:fake_get/fake_get.dart';

      List main() {
        var n = 5;
        return [
          0.obs,
          n.obs,
          ''.obs,
          'abc'.obs,
          <int>[].obs,
          [1, 2].obs,
          3.plus(4),
          n.plus(n),
          4.isEven,
          '\${7.obs}!',
        ];
      }
    ''';
    const expected = [
      'int:0',
      'int:5',
      'str:',
      'str:abc',
      'list:0',
      'list:2',
      7,
      10,
      true,
      'int:7!',
    ];

    test('native getters and methods on int, String and List', () {
      final compiler = Compiler();
      define(compiler);
      final program = compiler.compile({
        'example': {'main.dart': source},
      });
      final runtime = Runtime.ofProgram(program);
      register(runtime);
      final result = runtime.executeLib('package:example/main.dart', 'main');
      expect(plain(result), expected);
    });

    test('they survive serializing the program to bytecode', () {
      final compiler = Compiler();
      define(compiler);
      final runtime = compiler.compileWriteAndLoad({
        'example': {'main.dart': source},
      });
      register(runtime);
      final result = runtime.executeLib('package:example/main.dart', 'main');
      expect(plain(result), expected);
    });

    test('a library that is not imported adds nothing', () {
      final compiler = Compiler();
      define(compiler);
      final program = compiler.compile({
        'example': {'main.dart': 'dynamic main() => 0.obs;'},
      });
      final runtime = Runtime.ofProgram(program);
      register(runtime);
      expect(
        () => runtime.executeLib('package:example/main.dart', 'main'),
        throwsA(anything),
      );
    });

    test('an extension on a type does not apply to unrelated types', () {
      final compiler = Compiler();
      define(compiler);
      final program = compiler.compile({
        'example': {
          'main.dart': '''
            import 'package:fake_get/fake_get.dart';
            dynamic main() => true.obs;
          ''',
        },
      });
      final runtime = Runtime.ofProgram(program);
      register(runtime);
      expect(
        () => runtime.executeLib('package:example/main.dart', 'main'),
        throwsA(anything),
      );
    });
  });

  group('Type arguments reach bridged functions', () {
    const lib = 'package:fake_locator/fake_locator.dart';
    const locatorType = BridgeTypeRef(BridgeTypeSpec(lib, 'Locator'));
    final dynamicType = BridgeTypeAnnotation(
      BridgeTypeRef(CoreTypes.dynamic),
      nullable: true,
    );
    final objectType = BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.object));

    // `Locator.put(x)` stores an object; `Locator.find<T>()` returns the first
    // stored object that is a T, like GetX's `Get.find<T>()`.
    final locator = BridgeClassDef(
      BridgeClassType(locatorType),
      constructors: {},
      methods: {
        'put': BridgeMethodDef(
          BridgeFunctionDef(
            returns: dynamicType,
            params: [BridgeParameter('o', objectType, false)],
          ),
          isStatic: true,
        ),
        'find': BridgeMethodDef(
          BridgeFunctionDef(
            returns: dynamicType,
            generics: {'T': BridgeGenericParam(passTypeArgument: true)},
          ),
          isStatic: true,
        ),
        'pair': BridgeMethodDef(
          BridgeFunctionDef(
            returns: dynamicType,
            params: [BridgeParameter('first', objectType, false)],
            namedParams: [BridgeParameter('second', objectType, true)],
            generics: {
              'A': BridgeGenericParam(passTypeArgument: true),
              'B': BridgeGenericParam(),
              'C': BridgeGenericParam(passTypeArgument: true),
            },
          ),
          isStatic: true,
        ),
      },
      wrap: true,
    );

    Object? run(String source, {bool bytecode = false}) {
      final compiler = Compiler()..defineBridgeClass(locator);
      final files = {
        'example': {'main.dart': "import '$lib';\n$source"},
      };
      final runtime = bytecode
          ? compiler.compileWriteAndLoad(files)
          : Runtime.ofProgram(compiler.compile(files));
      final stored = <$Value>[];
      List<Object?>? lastPair;
      runtime
        ..registerBridgeFunc(lib, 'Locator.put', (rt, target, args) {
          stored.add(args[0]!);
          return args[0];
        })
        ..registerBridgeFunc(lib, 'Locator.find', (rt, target, args) {
          final id = $Type.runtimeTypeId(args[0]);
          for (final o in stored) {
            if (id == null || rt.isSubtypeOf(o.$getRuntimeType(rt), id)) {
              return o;
            }
          }
          return null;
        })
        ..registerBridgeFunc(lib, 'Locator.pair', (rt, target, args) {
          lastPair = [
            args.length,
            $Type.runtimeTypeId(args[2]) != null,
            $Type.runtimeTypeId(args[3]) != null,
          ];
          return $String('${lastPair}');
        });
      final result = runtime.executeLib('package:example/main.dart', 'main');
      return result is $Value ? result.$reified : result;
    }

    const classes = '''
      class Animal { String sound() => 'generic'; }
      class Dog extends Animal { String sound() => 'woof'; }
      class Cat extends Animal { String sound() => 'meow'; }
      class Other {}
    ''';

    for (final bytecode in [false, true]) {
      final mode = bytecode ? 'bytecode' : 'direct';

      test('find<T>() picks the instance of the written type [$mode]', () {
        expect(
          run('''
              $classes
              dynamic main() {
                Locator.put(Cat());
                Locator.put(Dog());
                return [
                  Locator.find<Dog>().sound(),
                  Locator.find<Cat>().sound(),
                ];
              }
            ''', bytecode: bytecode),
          ['woof', 'meow'],
        );
      });

      test('find<T>() accepts a supertype of the stored instance [$mode]', () {
        expect(
          run('''
              $classes
              dynamic main() {
                Locator.put(Dog());
                return Locator.find<Animal>().sound();
              }
            ''', bytecode: bytecode),
          'woof',
        );
      });

      test(
        'find<T>() finds nothing when no stored instance is a T [$mode]',
        () {
          expect(
            run('''
              $classes
              dynamic main() {
                Locator.put(Dog());
                return Locator.find<Other>() == null;
              }
            ''', bytecode: bytecode),
            true,
          );
        },
      );

      test('find() without a type argument sees null in its place [$mode]', () {
        expect(
          run('''
              $classes
              dynamic main() {
                Locator.put(Cat());
                return Locator.find().sound();
              }
            ''', bytecode: bytecode),
          'meow',
        );
      });

      test(
        'type arguments follow the positional and named parameters [$mode]',
        () {
          // 1 positional + 1 named + type args for A and C (B opts out).
          expect(
            run('''
              $classes
              dynamic main() => Locator.pair<Dog, Cat, Animal>(Dog());
            ''', bytecode: bytecode),
            '[4, true, true]',
          );
          expect(
            run('''
              $classes
              dynamic main() => Locator.pair(Dog(), second: Cat());
            ''', bytecode: bytecode),
            '[4, false, false]',
          );
        },
      );
    }
  });
}
