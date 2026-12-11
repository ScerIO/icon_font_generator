import 'package:icon_font_generator/src/otf/cff/char_string.dart';
import 'package:icon_font_generator/src/otf/cff/char_string_operator.dart';
import 'package:icon_font_generator/src/otf/cff/char_string_optimizer.dart';
import 'package:test/test.dart';

List<List<int>> _optimize(List<CharStringCommand> commands) {
  return CharStringOptimizer(true)
      .optimize(commands)
      .map((e) => e.operandList.map((o) => o.value!.toInt()).toList())
      .toList();
}

void main() {
  group('CharStringOptimizer', () {
    test('Keeps the delta of a later hhcurveto', () {
      final result = _optimize([
        CharStringCommand.hhcurveto([-18, -18, -24, -9, -25]),
        CharStringCommand.hhcurveto([-18, 0, -14, -14, -17]),
      ]);

      expect(result, [
        [-18, -18, -24, -9, -25],
        [-18, 0, -14, -14, -17],
      ]);
    });

    test('Keeps the delta of a later vvcurveto', () {
      final result = _optimize([
        CharStringCommand.vvcurveto([5, 10, 3, 4, 7]),
        CharStringCommand.vvcurveto([5, 0, 3, 4, 7]),
      ]);

      expect(result, [
        [5, 10, 3, 4, 7],
        [5, 0, 3, 4, 7],
      ]);
    });

    test('Merges hhcurveto without a leading delta', () {
      final result = _optimize([
        CharStringCommand.hhcurveto([-18, -18, -24, -9, -25]),
        CharStringCommand.hhcurveto([0, -14, -14, -17]),
      ]);

      expect(result, [
        [-18, -18, -24, -9, -25, 0, -14, -14, -17],
      ]);
    });

    test('Merges vvcurveto without a leading delta', () {
      final result = _optimize([
        CharStringCommand.vvcurveto([5, 10, 3, 4, 7]),
        CharStringCommand.vvcurveto([2, 3, 4, 7]),
      ]);

      expect(result, [
        [5, 10, 3, 4, 7, 2, 3, 4, 7],
      ]);
    });

    test('Keeps both lines of two equal vlineto', () {
      final result = _optimize([
        CharStringCommand.vlineto(5),
        CharStringCommand.vlineto(5),
      ]);

      expect(result, [
        [5],
        [5],
      ]);
    });

    test('Merges hlineto after a command ending on the other axis', () {
      final result = _optimize([
        CharStringCommand(hlineto, [
          CharStringOperand(10),
          CharStringOperand(20),
        ]),
        CharStringCommand.hlineto(30),
      ]);

      expect(result, [
        [10, 20, 30],
      ]);
    });
  });
}
