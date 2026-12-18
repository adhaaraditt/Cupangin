import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/data/fish_data.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/catalog_screen.dart';
import 'package:flutter_application_1/screens/detail_screen.dart';
import 'package:flutter_application_1/screens/main_navigation.dart';
import 'package:flutter_application_1/screens/onboarding_steps_screen.dart';
import 'package:flutter_application_1/screens/onboarding_welcome_screen.dart';
import 'package:flutter_application_1/screens/profile_screen.dart';
import 'package:flutter_application_1/screens/splash_screen.dart';
import 'package:flutter_application_1/widgets/cupangin_motion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Untouched Splash -> Welcome -> Auth OTP -> 3 Onboarding Steps -> New Dashboard',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const CupanginApp(
          home: SplashScreen(delay: Duration(milliseconds: 250)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Cupangin'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OnboardingWelcomeScreen), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Sign in to Cupangin'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'andi.cupang@gmail.com',
      );
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Verify your email'), findsOneWidget);

      await tester.tap(find.text('Use demo code 530547'));
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Signing you in...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OnboardingStepsScreen), findsOneWidget);

      await tester.tap(find.text('Connect Google'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Get tracking updates'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.ensureVisible(find.text('Everything'));
      await tester.tap(find.text('Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigation), findsOneWidget);
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Featured Products'), findsOneWidget);
    },
  );

  testWidgets('New Dashboard, Catalog, Orders, Favorites, Detail, Profile render cleanly on 375px', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CupanginApp(home: MainNavigation()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Featured Products'), findsOneWidget);
    expect(find.text('Shop Now'), findsOneWidget);

    await tester.tap(find.text('Orders').last);
    await tester.pumpAndSettle();
    expect(find.text('Order Summary'), findsOneWidget);

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsWidgets);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Sell your bettas on Cupangin'), findsOneWidget);

    await tester.pumpWidget(const CupanginApp(home: CatalogScreen()));
    await tester.pumpAndSettle();
    expect(find.text('View your cart'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);

    await tester.pumpWidget(
      CupanginApp(home: DetailScreen(fish: fishList.first)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Betta Details'), findsOneWidget);
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Added to Cart'), findsOneWidget);
    await tester.tap(find.text('Keep Browsing'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const CupanginApp(home: ProfileScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Quick Settings'), findsOneWidget);
    await tester.tap(find.text('Notifications & Tracking'));
    await tester.pumpAndSettle();
    expect(find.text('Live delivery tracking alerts'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('CupanginPressable is keyboard-focusable and activates on Enter', (
    WidgetTester tester,
  ) async {
    int tapCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CupanginPressable(
              onTap: () => tapCount++,
              child: const Text('Keyboard Action'),
            ),
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(tapCount, 1);
  });

  testWidgets('Main screens hold up without overflow at 200% text scale', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const CupanginApp(home: MainNavigation()));
    await tester.pumpAndSettle();
    expect(find.text('Featured Products'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Orders').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const CupanginApp(home: CatalogScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Filter'), findsOneWidget);
  });
}
