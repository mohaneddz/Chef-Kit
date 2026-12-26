import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/phone_contrast.dart';

void main() {
  testWidgets('pale text is reported and dark text is not', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              Text('pale', style: TextStyle(color: Color(0xFFBBBBBB))),
              Text('dark', style: TextStyle(color: Color(0xFF222222))),
              TextButton(onPressed: null, child: Text('disabled')),
            ],
          ),
        ),
      ),
    );

    final failures = await lowContrastText(tester);

    expect(failures, hasLength(1));
    expect(failures.single, startsWith('pale:'));
  });
}
