import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elzoco_hrm/main.dart';

void main() {
  test('only admin and senior roles have full system access', () {
    expect(hasFullSystemAccessRole('admin'), isTrue);
    expect(hasFullSystemAccessRole('senior'), isTrue);
    expect(hasFullSystemAccessRole('manager'), isFalse);
    expect(hasFullSystemAccessRole('supervisor'), isFalse);
    expect(hasFullSystemAccessRole('supervisor_manager'), isFalse);
  });

  testWidgets('employee dossier uses midnight surfaces and readable headings', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: EmployeeDossierScreen(
        dossier: {
          'employee': {'name': 'کارمند نمونه', 'personnel_code': '140507001', 'post': 'آشپز'},
          'bank': <String, dynamic>{},
          'payroll': <String, dynamic>{},
          'leave_balance': <String, dynamic>{},
          'payslips': <dynamic>[],
          'profile_fields': <dynamic>[],
          'advances': <dynamic>[],
          'leaves': <dynamic>[],
        },
        onSlip: (_) async {},
      ),
    ));

    final headingFinder = find.text('اطلاعات هویتی');
    final heading = tester.widget<Text>(headingFinder);
    expect(heading.style?.color, ink);
    final ancestors = tester.widgetList<Container>(
      find.ancestor(of: headingFinder, matching: find.byType(Container)),
    );
    expect(
      ancestors.any((container) {
        final decoration = container.decoration;
        return decoration is BoxDecoration && decoration.color == surface;
      }),
      isTrue,
    );
  });

  testWidgets('role selection screen renders employee and manager choices', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: RoleSelection(onSelect: (_) {}),
      ),
    ));

    expect(find.text('ELZOCO'), findsOneWidget);
    expect(find.text('به الزوکو خوش آمدید'), findsOneWidget);
    expect(find.text('کارمند'), findsOneWidget);
    expect(find.text('مدیر و سرپرست'), findsOneWidget);
    expect(find.text('برای ورود، نوع حساب کاربری خود را انتخاب کنید'), findsOneWidget);
  });

  testWidgets('selecting a role invokes the role callback', (tester) async {
    String? selected;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: RoleSelection(onSelect: (kind) => selected = kind),
      ),
    ));

    await tester.tap(find.text('کارمند'));
    expect(selected, 'employee');
    await tester.tap(find.text('مدیر و سرپرست'));
    expect(selected, 'manager');
  });

  test('employee status badge colors meet WCAG AA contrast', () {
    double contrastRatio(Color foreground, Color background) {
      final foregroundLuminance = foreground.computeLuminance();
      final backgroundLuminance = background.computeLuminance();
      final lighter = foregroundLuminance > backgroundLuminance
          ? foregroundLuminance
          : backgroundLuminance;
      final darker = foregroundLuminance > backgroundLuminance
          ? backgroundLuminance
          : foregroundLuminance;
      return (lighter + 0.05) / (darker + 0.05);
    }

    expect(
      contrastRatio(
        employeeStatusTextColor(true),
        employeeStatusBackgroundColor(true),
      ),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(
        employeeStatusTextColor(false),
        employeeStatusBackgroundColor(false),
      ),
      greaterThanOrEqualTo(4.5),
    );
  });
}
