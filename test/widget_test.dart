import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:primeiro_flutter/main.dart';

void main() {
  testWidgets('Calculator app smoke test — shows display', (tester) async {
    // Use a realistic phone viewport to avoid overflow in the constrained test harness.
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // The calculator display starts with '0'.
    expect(find.text('0'), findsWidgets);
  });
}
