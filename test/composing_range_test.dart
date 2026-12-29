import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_syntax_controller/native_syntax_controller.dart';

void main() {
  testWidgets(
    'composition crosses tokens without changing their syntax styles',
    (tester) async {
      const key = ValueKey('host');
      await tester.pumpWidget(const SizedBox(key: key));
      final context = tester.element(find.byKey(key));
      final controller = SyntaxHighlightingController(
        customStyles: const {'number': TextStyle(color: Color(0xff006600))},
      );
      addTearDown(controller.dispose);
      // The emoji takes two UTF-16 code units. The marked part is UM(1.
      controller.value = const TextEditingValue(
        text: '😀SUM(12+3)',
        composing: TextRange(start: 3, end: 7),
      );

      List<TextSpan> build({bool withComposing = true}) {
        final span = controller.buildTextSpan(
          context: context,
          withComposing: withComposing,
        );
        expect(span.toPlainText(), controller.text);
        return span.children!.cast<TextSpan>();
      }

      String underlined(List<TextSpan> spans) => spans
          .where((s) => s.style?.decoration == TextDecoration.underline)
          .map((s) => s.text)
          .join();

      final spans = build();
      expect(underlined(spans), 'UM(1');
      for (final word in ['S', 'UM']) {
        final part = spans.singleWhere((span) => span.text == word);
        expect(part.style?.fontWeight, FontWeight.bold);
      }
      for (final digit in ['1', '2']) {
        final part = spans.singleWhere((span) => span.text == digit);
        expect(part.style?.color, const Color(0xff006600));
      }

      expect(underlined(build(withComposing: false)), isEmpty);
      controller.clearComposing();
      expect(underlined(build()), isEmpty);
    },
  );

  testWidgets('preserves decorations on plain composing text', (tester) async {
    const key = ValueKey('host');
    await tester.pumpWidget(const SizedBox(key: key));
    final controller = SyntaxHighlightingController();
    addTearDown(controller.dispose);
    controller.value = const TextEditingValue(
      text: '日本',
      composing: TextRange(start: 0, end: 2),
    );
    final span = controller.buildTextSpan(
      context: tester.element(find.byKey(key)),
      withComposing: true,
      style: const TextStyle(decoration: TextDecoration.lineThrough),
    );
    final decoration = (span.children!.single as TextSpan).style!.decoration!;
    expect(decoration.contains(TextDecoration.underline), isTrue);
    expect(decoration.contains(TextDecoration.lineThrough), isTrue);
  });
}
