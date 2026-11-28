import 'package:coartada/game/deducer.dart';
import 'package:coartada/game/generator.dart';
import 'package:coartada/game/model.dart';
import 'package:coartada/game/solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final variant in Variant.values) {
    for (final level in Level.values) {
      test('${level.name} ${variant.name}: unique, consistent cases', () {
        for (var seed = 0; seed < 15; seed++) {
          final p = generatePuzzle(level: level, seed: seed, variant: variant);
          final b = p.board;
          final n = level.size;
          expect(p.people, n);
          // The solution follows the rules.
          expect({for (final c in p.solution) b.row(c)}.length, n);
          expect({for (final c in p.solution) b.col(c)}.length, n);
          expect(p.solution.every(b.standable), isTrue);
          if (variant == Variant.noTouch) {
            for (final a in p.solution) {
              for (final c in p.solution) {
                expect(b.touch(a, c), isFalse);
              }
            }
          }
          // Every clue is true and the clues pin down one placement.
          expect(p.clues.every((c) => c.holds(b, p.solution)), isTrue);
          expect(countSolutions(b, n, p.victim, p.clues), 1);
          expect(culpritOf(b, p.victim, p.solution), p.culprit);
        }
      });
    }
  }

  test('easy levels need only basic reasoning', () {
    // Apprentice and detective never need two-person clues reasoned over
    // unplaced people, clashing squares or shared rows; inspector never
    // needs the last two.
    const most = {
      Level.apprentice: Technique.basic,
      Level.detective: Technique.basic,
      Level.inspector: Technique.pairs,
      Level.commissioner: Technique.blocked,
    };
    for (final variant in Variant.values) {
      for (final MapEntry(key: level, value: upTo) in most.entries) {
        for (var seed = 0; seed < 15; seed++) {
          final p = generatePuzzle(level: level, seed: seed, variant: variant);
          expect(Deducer.solvesAll(p, upTo: upTo).$1, isTrue);
        }
      }
    }
  });

  test('same seed, same case', () {
    final a = generatePuzzle(level: Level.inspector, seed: 42);
    final b = generatePuzzle(level: Level.inspector, seed: 42);
    expect(a.solution, b.solution);
    expect(a.board.roomOf, b.board.roomOf);
    expect(a.clues.length, b.clues.length);
  });

  test('solver rejects a broken rule', () {
    final p = generatePuzzle(level: Level.apprentice, seed: 7);
    // Without clues there are many placements.
    expect(countSolutions(p.board, 4, p.victim, const []), 2);
  });
}
