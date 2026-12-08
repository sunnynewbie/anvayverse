import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/widgets/custom_error_widget.dart';
import 'package:bhaktivaani/shared/widgets/paper/paper_bottom_nav.dart';
import 'package:bhaktivaani/features/navigation/presentation/bloc/navigation_event.dart';
import 'package:bhaktivaani/features/splash/presentation/pages/splash_page.dart';

import '../../helpers/test_helper.dart';

void main() {
  group('Widget Tests with Multi-Language Localization', () {
    testWidgets('CustomErrorWidget displays English error title and retry text', (tester) async {
      final details = FlutterErrorDetails(exception: Exception('Network timeout'));

      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: CustomErrorWidget(details),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('CustomErrorWidget displays Gujarati error title and retry text in Gujarati locale', (tester) async {
      final details = FlutterErrorDetails(exception: Exception('Connection failed'));

      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: CustomErrorWidget(details),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ક્ષતિ આવી છે'), findsOneWidget);
      expect(find.text('ફરીથી પ્રયાસ કરો'), findsOneWidget);
    });

    testWidgets('CustomErrorWidget displays Tamil error strings in Tamil locale', (tester) async {
      final details = FlutterErrorDetails(exception: Exception('Tamil error'));

      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('ta'),
          child: CustomErrorWidget(details),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ஒரு பிழை ஏற்பட்டது'), findsOneWidget);
      expect(find.text('மீண்டும் முயற்சிக்கவும்'), findsOneWidget);
    });

    testWidgets('PaperBottomNav renders all 5 tabs localized and handles selection', (tester) async {
      AppTab? selectedTab;

      // English
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: PaperBottomNav(
            activeTab: AppTab.home,
            onTabSelected: (tab) => selectedTab = tab,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('Explore'));
      expect(selectedTab, AppTab.worlds);

      // Gujarati
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: PaperBottomNav(
            activeTab: AppTab.worlds,
            onTabSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ગૃહ'), findsOneWidget);
      expect(find.text('વિશ્વ'), findsOneWidget);
      expect(find.text('શોધો'), findsOneWidget);
      expect(find.text('સાચવેલ'), findsOneWidget);
      expect(find.text('સેટિંગ્સ'), findsOneWidget);
    });

    testWidgets('SplashPage renders branding app icon, title, and sacred mantra', (tester) async {
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: const SplashPage(autoNavigate: false),
        ),
      );
      await tester.pump();

      // Verify app icon image is displayed
      expect(find.byType(Image), findsOneWidget);

      // Verify Story World titles
      expect(find.text('અન્વય'), findsOneWidget);
      expect(find.text('A N V A Y'), findsOneWidget);
      expect(find.text('પવિત્ર ભારતીય કથા સાહિત્ય'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}

