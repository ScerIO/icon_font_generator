import 'char_string.dart';
import 'char_string_operator.dart';

class CharStringOptimizer {
  CharStringOptimizer(bool isCFF1)
      : _limits = CharStringInterpreterLimits(isCFF1);

  final CharStringInterpreterLimits _limits;

  /// Returns true, if commands were compacted
  bool _tryToCompactSameOperator(
      CharStringCommand prev, CharStringCommand next) {
    final prevOpnds = prev.operandList;
    final currOpnds = next.operandList;

    final mergedArgLength = prevOpnds.length + currOpnds.length;

    if (mergedArgLength > _limits.argumentStackLimit) {
      // Can't optimize because of argument stack limit
      return false;
    }

    if (prev.operator != next.operator) {
      // Different operators
      return false;
    }

    final op = next.operator;

    if (op == rlineto) {
      prevOpnds.addAll(currOpnds);
      return true;
    } else if (op == hlineto || op == vlineto) {
      // The lines alternate axes, so an even count ends on the other axis and
      // the next command's first line can follow it; every operand is a line.
      if (prevOpnds.length.isEven) {
        prevOpnds.addAll(currOpnds);
        return true;
      }
    } else if (op == rrcurveto) {
      prevOpnds.addAll(currOpnds);
      return true;
    } else if (op == hhcurveto || op == vvcurveto) {
      // Only the first curve of a command may carry the optional delta.
      final currHasDelta = currOpnds.length % 4 != 0;

      if (!currHasDelta) {
        prevOpnds.addAll(currOpnds);
        return true;
      }
    }

    return false;
  }

  static List<CharStringCommand> _optimizeEmpty(
      List<CharStringCommand> commandList) {
    return commandList.where((e) {
      final everyOperandIsZero = e.operandList.every((o) => o.value == 0);
      final isCurveToOperator = [
        rrcurveto,
        vvcurveto,
        hhcurveto,
        vhcurveto,
        hvcurveto
      ].contains(e.operator);

      if (isCurveToOperator) {
        return !everyOperandIsZero;
      }

      return true;
    }).toList();
  }

  List<CharStringCommand> _optimizeCommandsWithSameOperators(
      List<CharStringCommand> commandList) {
    if (commandList.isEmpty) {
      return [];
    }

    final newCommandList = <CharStringCommand>[commandList.first.copy()];

    for (var i = 1; i < commandList.length; i++) {
      final prev = newCommandList.last;
      final next = commandList[i].copy();

      final optimized = _tryToCompactSameOperator(prev, next);
      if (!optimized) {
        newCommandList.add(next);
      }
    }

    return newCommandList;
  }

  List<CharStringCommand> optimize(List<CharStringCommand> commandList) {
    return _optimizeCommandsWithSameOperators(_optimizeEmpty(commandList));
  }
}
