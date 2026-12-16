import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/fish_data.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screens/detail_screen.dart';
import 'package:flutter_application_1/screens/main_navigation.dart';
import 'package:flutter_application_1/screens/onboarding_steps_screen.dart';
import 'package:flutter_application_1/screens/onboarding_welcome_screen.dart';
import 'package:flutter_application_1/screens/profile_screen.dart';
import 'package:flutter_application_1/screens/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Full Shop-style onboarding flow from Splash -> Welcome -> Auth OTP -> 3 Steps -> Home',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 1. Splash screen -> transitions to Orbiting Welcome screen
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

      // 2. Tap Get Started -> opens iOS Sign-In Modal Sheet
      await tester.tap(find.text('Get Started'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Sign in to Cupangin'), findsOneWidget);
      expect(find.text('cupangin.app'), findsOneWidget);

      // 3. Enter email & tap Continue -> Verify your email (6-digit OTP)
      await tester.enterText(
        find.byType(TextField).first,
        'andi.cupang@gmail.com',
      );
      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text('andi.cupang@gmail.com'), findsOneWidget);

      // 4. Tap demo code -> highlights blue -> Signing you in... -> OnboardingStepsScreen
      await tester.tap(find.text('Use demo code 530547'));
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Signing you in...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OnboardingStepsScreen), findsOneWidget);
      expect(find.text('Track all of your orders in one\nplace'), findsOneWidget);
      expect(find.text('Connect Google'), findsOneWidget);

      // 5. Step 1 -> Step 2 (Tracking updates)
      await tester.tap(find.text('Connect Google'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Follow your order every step\nof the way'), findsOneWidget);
      expect(find.text('Get tracking updates'), findsOneWidget);

      // 6. Step 2 -> Step 3 (What are you shopping for?)
      await tester.tap(find.text('Get tracking updates'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('What are you\nshopping for?'), findsOneWidget);

      // Select Everything -> Next button appears -> tap Next
      await tester.ensureVisible(find.text('Everything'));
      await tester.tap(find.text('Everything'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // 7. Lands on MainNavigation with Home Skeleton -> then resolves to Home Feed
      expect(find.byType(MainNavigation), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('SAMUDRA BETTA'), findsOneWidget);
      expect(find.text('Keep going'), findsOneWidget);
    },
  );

  testWidgets('All Cupangin screens render cleanly on 375px mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CupanginApp(home: MainNavigation()));
    await tester.pumpAndSettle();

    expect(find.text('SAMUDRA BETTA'), findsOneWidget);
    expect(find.text('Shop all'), findsOneWidget);

    // Saved tab
    await tester.tap(find.bySemanticsLabel('Saved').last);
    await tester.pumpAndSettle();
    expect(find.text('Collections'), findsOneWidget);
    expect(find.text('Favs'), findsOneWidget);

    // Explore tab
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);

    // Orders tab
    await tester.tap(find.byIcon(Icons.inventory_2_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsOneWidget);

    // Detail screen + Phone 3 Header + Add to Bag pop-up
    await tester.pumpWidget(
      CupanginApp(home: DetailScreen(fish: fishList.first)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Betta Details'), findsOneWidget);
    expect(find.text('Cupangin Live Arrival Guarantee'), findsOneWidget);
    await tester.tap(find.text('Add to Bag'));
    await tester.pumpAndSettle();
    expect(find.text('Added to Bag'), findsOneWidget);
    await tester.tap(find.text('Keep Browsing'));
    await tester.pumpAndSettle();

    // Profile screen + Phone 2 Dark Header Settings button -> Settings pop-up
    await tester.pumpWidget(const CupanginApp(home: ProfileScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Live delivery tracking alerts'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
  });
}
