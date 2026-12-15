import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grandpa_survivors/main.dart';

void main() {
  testWidgets('game starts on the rules screen without layout exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1180, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GrandpaSurvivors());

    expect(find.text('GRANDPA SURVIVORS'), findsOneWidget);
    expect(find.textContaining('MAX 5 WEAPONS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
