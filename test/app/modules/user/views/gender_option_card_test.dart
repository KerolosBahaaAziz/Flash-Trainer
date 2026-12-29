import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/views/widgets/gender_option_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<int>> pumpCard(WidgetTester tester,
      {required bool selected}) async {
    final taps = <int>[];
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        home: Scaffold(
          body: GenderOptionCard(
            gender: Gender.female,
            selected: selected,
            onTap: () => taps.add(1),
          ),
        ),
      ),
    ));
    return taps;
  }

  testWidgets('announced as a radio option with its state', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, selected: true);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Female')),
      containsSemantics(
        label: 'Female',
        hasCheckedState: true,
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('can be focused and chosen with the keyboard', (tester) async {
    final taps = await pumpCard(tester, selected: false);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();

    expect(taps, [1]);
  });
}
