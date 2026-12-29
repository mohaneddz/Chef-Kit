import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, theme) in [('light', lightTheme), ('dark', darkTheme)]) {
    testWidgets('a $name snack bar leaves the docked button in place', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            floatingActionButton: FloatingActionButton(onPressed: () {}),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: const SizedBox(height: 80),
          ),
        ),
      );
      final button = find.byType(FloatingActionButton);
      final before = tester.getRect(button);

      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .showSnackBar(const SnackBar(content: Text('Saved')));
      await tester.pumpAndSettle();

      expect(tester.getRect(button), before);
    });
  }
}
