import 'dart:math';

import 'package:dart_eval/src/eval/shared/stdlib/core/base.dart';
import 'package:dart_eval/src/eval/shared/stdlib/core/num.dart';

/// Format a dart_eval stack sample for printing.
String formatStackSample(
  List st0,
  int size, [
  int? frameOffset,
  int depth = 0,
]) {
  // Frames of closures refer to the frames they were created in, and so on
  // without end, so the nesting printed is bounded.
  if (depth >= 2) return '[...]';
  // The args list is a typed view (`List<$Value?>`) that can hold raw values;
  // reading it through that view throws a cast error and hides the real
  // exception, so read the elements untyped.
  final st = st0.cast<Object?>();
  final sb = StringBuffer('[');
  var i = 0;
  if (frameOffset != null) {
    i = max(0, frameOffset - size ~/ 1.3);
  }
  final end = min(i + size, st.length);
  for (; i < end; i++) {
    final s = st[i];
    if (i == frameOffset) {
      sb.write('*');
    }
    sb.write('L$i: ');
    if (s is List) {
      sb.write(formatStackSample(s, 3, null, depth + 1));
    } else if (s is String) {
      sb.write('"$s"');
    } else if (s is $num) {
      sb.write('\$$s');
    } else {
      sb.write(_describe(s));
    }
    if (i < end - 1) {
      sb.write(', ');
    }
  }
  sb.write(']');
  return sb.toString();
}

class EvalUnknownPropertyException implements Exception {
  const EvalUnknownPropertyException(this.name);

  final String name;

  @override
  String toString() => 'EvalUnknownPropertyException ($name)';
}

class InvalidUnboxedValueException implements Exception {
  const InvalidUnboxedValueException(this.message, this.value);

  final String message;
  final Object? value;

  @override
  String toString() =>
      'InvalidUnboxedValueException: $message (${value?.runtimeType})';
}

class ProgramExit implements Exception {
  final int exitCode;

  ProgramExit(this.exitCode);
}

/// `toString()` of [value] that never throws and never recurses without end:
/// it is used to describe an error, and must not hide it with another.
String safeToString(Object? value) {
  try {
    return '$value';
  } on StackOverflowError {
    return '<${value.runtimeType}: toString() overflowed the stack>';
  } catch (_) {
    return '<${value.runtimeType}: toString() threw>';
  }
}

/// A short, bounded description of a stack value: scalars as themselves,
/// everything else by type (an object's own `toString()` may be arbitrarily
/// large or cyclic, such as a frame captured by a closure).
String _describe(Object? value) {
  if (value == null || value is num || value is bool) return '$value';
  if (value is $String) {
    final text = value.$value;
    return '\$"${text.length <= 60 ? text : '${text.substring(0, 57)}...'}"';
  }
  if (value is $bool) return '\$${value.$value}';
  return "Instance of '${value.runtimeType}'";
}
