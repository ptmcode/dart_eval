import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:dart_eval/src/eval/compiler/declaration/enum.dart';
import 'package:dart_eval/src/eval/compiler/errors.dart';
import 'package:dart_eval/src/eval/compiler/model/compilation_unit.dart';
import 'package:dart_eval/src/eval/compiler/model/diagnostic_mode.dart';

/// A unit of Dart source code, from a file or String.
class DartSource {
  DartSource(String uri, String source)
    : uri = Uri.parse(uri),
      stringSource = source,
      fileSource = null;

  DartSource.file(String uri, File file)
    : uri = Uri.parse(uri),
      fileSource = file,
      stringSource = null;

  /// A `package`, `dart`, or `file` URI
  final Uri uri;
  final String? stringSource;
  final File? fileSource;

  /// Load the source code from the filesystem or a String and parse it
  /// (internally using [parseString] from the Dart analyzer) into an AST
  DartCompilationUnit load(DiagnosticMode diagnosticMode) {
    LibraryDirective? libraryDirective;
    PartOfDirective? partOfDirective;

    final imports = <ImportDirective>[];
    final exports = <ExportDirective>[];
    final parts = <PartDirective>[];

    final unit = _parse(toString(), diagnosticMode);
    for (final directive in unit.directives) {
      if (directive is ImportDirective) {
        imports.add(directive);
      } else if (directive is ExportDirective) {
        exports.add(directive);
      } else if (directive is PartDirective) {
        parts.add(directive);
      } else if (directive is PartOfDirective) {
        if (partOfDirective != null) {
          throw CompileError(
            'Library $uri must not contain multiple "part of" directives',
          );
        }
        partOfDirective = directive;
      } else if (directive is LibraryDirective) {
        if (libraryDirective != null) {
          throw CompileError(
            'Library $uri must not contain multiple "library" directives',
          );
        }
        libraryDirective = directive;
      }
    }

    if (partOfDirective != null && imports.isNotEmpty) {
      throw CompileError(
        "Library $uri is a part, so it can't have 'import' directives",
      );
    }

    if (partOfDirective != null && exports.isNotEmpty) {
      throw CompileError(
        "Library $uri is a part, so it can't have 'export' directives",
      );
    }

    if (partOfDirective != null && parts.isNotEmpty) {
      throw CompileError(
        "Library $uri is a part, so it can't have 'part' directives",
      );
    }

    return DartCompilationUnit(
      uri,
      imports: imports,
      exports: exports,
      parts: parts,
      declarations: unit.declarations,
      library: libraryDirective,
      partOf: partOfDirective,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is DartSource) {
      return uri == other.uri &&
          stringSource == other.stringSource &&
          fileSource == other.fileSource;
    }
    return false;
  }

  @override
  int get hashCode => Object.hash(uri, stringSource, fileSource);

  @override
  String toString() {
    final String source;
    if (stringSource != null) {
      source = stringSource!;
    } else {
      source = fileSource!.readAsStringSync();
    }
    return source;
  }
}

CompilationUnit _parse(String source, DiagnosticMode diagnosticMode) {
  var d = parseString(content: source, throwIfDiagnostics: false);
  if (d.errors.every((e) => e.severity != Severity.error)) {
    // Source-level rewrites, applied back to front so offsets stay valid:
    // enums get `values` and `toString()`, and `mixin M on B {}` becomes
    // `abstract class M extends B {}` (see declaration/mixin.dart).
    final edits = <int, (int, String)>{}; // start -> (end, replacement)
    for (final dec in d.unit.declarations) {
      final body = dec is EnumDeclaration ? dec.body : null;
      if (dec is EnumDeclaration && body is BlockEnumBody) {
        final text = implicitEnumMembersSource(dec);
        if (text != null) {
          edits[body.rightBracket.offset] = (body.rightBracket.offset, text);
        }
      } else if (dec is MixinDeclaration) {
        edits[dec.mixinKeyword.offset] = (
          dec.mixinKeyword.end,
          'abstract class',
        );
        final on = dec.onClause;
        if (on != null && on.superclassConstraints.isNotEmpty) {
          final first = on.superclassConstraints.first;
          edits[on.offset] = (on.end, 'extends ${first.toSource()}');
        }
      }
    }
    _inlineTypedefs(d.unit, edits);
    if (edits.isNotEmpty) {
      final starts = edits.keys.toList()..sort((a, b) => b.compareTo(a));
      var patched = source;
      for (final o in starts) {
        final (end, text) = edits[o]!;
        patched = patched.substring(0, o) + text + patched.substring(end);
      }
      final d2 = parseString(content: patched, throwIfDiagnostics: false);
      if (d2.errors.every((e) => e.severity != Severity.error)) d = d2;
    }
  }
  if (d.errors.isNotEmpty) {
    for (final error in d.errors) {
      if (error.severity == Severity.error &&
          (diagnosticMode == DiagnosticMode.throwIfError ||
              diagnosticMode == DiagnosticMode.throwIfErrorOrWarning ||
              diagnosticMode == DiagnosticMode.throwErrorPrintWarnings ||
              diagnosticMode == DiagnosticMode.throwErrorPrintAll)) {
        throw CompileError('Parsing error: ${error.message}');
      }
      if (error.severity == Severity.warning &&
          diagnosticMode == DiagnosticMode.throwIfErrorOrWarning) {
        throw CompileError('Parsing warning: ${error.message}');
      }
      if (error.severity == Severity.error &&
          diagnosticMode != DiagnosticMode.ignore) {
        print('Parsing error: ${error.message}');
      }
      if (error.severity == Severity.warning &&
          (diagnosticMode == DiagnosticMode.printAll ||
              diagnosticMode == DiagnosticMode.printErrorsAndWarnings ||
              diagnosticMode == DiagnosticMode.throwErrorPrintWarnings ||
              diagnosticMode == DiagnosticMode.throwErrorPrintAll)) {
        print('Parsing warning: ${error.message}');
      }
      if (error.severity == Severity.info &&
          (diagnosticMode == DiagnosticMode.printAll ||
              diagnosticMode == DiagnosticMode.printErrorsAndWarnings ||
              diagnosticMode == DiagnosticMode.throwErrorPrintWarnings ||
              diagnosticMode == DiagnosticMode.throwErrorPrintAll)) {
        print('Parsing info: ${error.message}');
      }
    }
  }
  return d.unit;
}

/// `typedef Callback = void Function(int);` and `typedef Ints = List<int>;`
/// are compiled away: the declaration is removed and every use of the name
/// becomes the type it stands for (function types become plain `Function`).
/// Generic typedefs are left to the user of the name to erase.
void _inlineTypedefs(CompilationUnit unit, Map<int, (int, String)> edits) {
  final aliases = <String, String>{};
  final declarations = <int>{};
  for (final dec in unit.declarations) {
    if (dec is GenericTypeAlias) {
      final type = dec.type;
      aliases[dec.name.lexeme] = type is GenericFunctionType
          ? 'Function'
          : type.toSource();
      edits[dec.offset] = (dec.end, '');
      declarations.add(dec.offset);
    } else if (dec is FunctionTypeAlias) {
      aliases[dec.name.lexeme] = 'Function';
      edits[dec.offset] = (dec.end, '');
      declarations.add(dec.offset);
    }
  }
  if (aliases.isEmpty) return;
  unit.accept(_TypedefUseVisitor(aliases, declarations, edits));
}

class _TypedefUseVisitor extends RecursiveAstVisitor<void> {
  _TypedefUseVisitor(this.aliases, this.declarations, this.edits);

  final Map<String, String> aliases;
  final Set<int> declarations;
  final Map<int, (int, String)> edits;

  @override
  void visitGenericTypeAlias(GenericTypeAlias node) {
    // The alias's own declaration is removed; uses inside it go with it.
  }

  @override
  void visitFunctionTypeAlias(FunctionTypeAlias node) {}

  @override
  void visitNamedType(NamedType node) {
    final replacement = aliases[node.name.lexeme];
    if (replacement != null && node.importPrefix == null) {
      edits[node.offset] = (
        node.end,
        replacement + (node.question != null ? '?' : ''),
      );
      return; // type arguments of a typedef use go with it
    }
    super.visitNamedType(node);
  }
}
