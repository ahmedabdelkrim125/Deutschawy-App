import 'package:deutschawy/core/theme/app_theme.dart';
import 'package:deutschawy/core/utils/responsive_extension.dart';
import 'package:deutschawy/core/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app snackbar slides in from the top and can be dismissed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ResponsiveInit(
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => AppSnackBar.show(context, 'Saved'),
                  child: const Text('Show'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final message = find.text('Saved');
    expect(message, findsOneWidget);
    expect(tester.getTopLeft(message).dy, lessThan(140));

    await tester.tap(message);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(message, findsNothing);
  });
}
