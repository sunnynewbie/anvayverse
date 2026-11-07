import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/widgets/custom_error_widget.dart';
import 'package:bhaktivaani/core/widgets/figma_bottom_nav_tray.dart';
import 'package:bhaktivaani/features/deities/domain/usecases/get_deities_usecase.dart';
import 'package:bhaktivaani/features/deities/presentation/bloc/deity_bloc.dart';
import 'package:bhaktivaani/features/deities/presentation/pages/deity_explorer_page.dart';
import 'package:bhaktivaani/features/library/domain/usecases/get_search_suggestions_usecase.dart';
import 'package:bhaktivaani/features/library/domain/usecases/get_works_usecase.dart';
import 'package:bhaktivaani/features/library/domain/usecases/search_works_usecase.dart';
import 'package:bhaktivaani/features/navigation/presentation/bloc/navigation_event.dart';
import 'package:bhaktivaani/features/search/presentation/bloc/search_bloc.dart';
import 'package:bhaktivaani/features/search/presentation/pages/search_page.dart';
import 'package:bhaktivaani/features/splash/presentation/pages/splash_page.dart';
import 'package:bhaktivaani/shared/widgets/app_checkbox.dart';
import 'package:bhaktivaani/shared/widgets/app_switch.dart';
import 'package:bhaktivaani/shared/widgets/app_text_field.dart';
import 'package:bhaktivaani/shared/widgets/deity_avatar_tile.dart';
import 'package:bhaktivaani/shared/widgets/work_card_tile.dart';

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

    testWidgets('DeityAvatarTile displays localized name for active locale', (tester) async {
      bool tapped = false;

      // 1. English
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: DeityAvatarTile(
            deity: mockDeityModel,
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lord Shiva'), findsOneWidget);

      await tester.tap(find.byType(DeityAvatarTile));
      expect(tapped, isTrue);

      // 2. Gujarati
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: DeityAvatarTile(
            deity: mockDeityModel,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('શિવ'), findsOneWidget);

      // 3. Tamil
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('ta'),
          child: DeityAvatarTile(
            deity: mockDeityModel,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('சிவன்'), findsOneWidget);
    });

    testWidgets('WorkCardTile displays localized title according to active locale', (tester) async {
      bool tapped = false;

      // 1. English
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: WorkCardTile(
            work: mockWorkModel,
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shiv Tandav Stotram'), findsWidgets);
      await tester.tap(find.byType(WorkCardTile));
      expect(tapped, isTrue);

      // 2. Gujarati
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: WorkCardTile(
            work: mockWorkModel,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('શિવ તાંડવ સ્તોત્રમ'), findsOneWidget);

      // 3. Hindi
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('hi'),
          child: WorkCardTile(
            work: mockWorkModel,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('शिव तांडव स्तोत्रम'), findsOneWidget);
    });

    testWidgets('FigmaBottomNavTray renders all 5 tabs localized and handles selection', (tester) async {
      AppTab? selectedTab;

      // English
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: FigmaBottomNavTray(
            activeTab: AppTab.home,
            onTabSelected: (tab) => selectedTab = tab,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Deities'), findsOneWidget);
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Nitya Niyam'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);

      await tester.tap(find.text('Library'));
      expect(selectedTab, AppTab.library);

      // Gujarati
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: FigmaBottomNavTray(
            activeTab: AppTab.library,
            onTabSelected: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ગૃહ'), findsOneWidget);
      expect(find.text('દેવ દર્શન'), findsOneWidget);
      expect(find.text('સંગ્રહ'), findsOneWidget);
      expect(find.text('નિત્ય નિયમ'), findsOneWidget);
      expect(find.text('શોધો'), findsOneWidget);
    });

    testWidgets('AppTextField renders label, clear button, and accepts typing', (tester) async {
      final controller = TextEditingController(text: 'Om Namah Shivaya');

      await tester.pumpWidget(
        createLocalizedTestWidget(
          child: AppTextField(
            controller: controller,
            label: 'Search Prayer',
            hintText: 'Enter mantra',
            showClearButton: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Search Prayer'), findsOneWidget);
      expect(find.text('Om Namah Shivaya'), findsOneWidget);

      // Tapping clear button clears text
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
    });

    testWidgets('AppCheckbox toggles and renders accessible label', (tester) async {
      bool isChecked = false;

      await tester.pumpWidget(
        createLocalizedTestWidget(
          child: StatefulBuilder(
            builder: (context, setState) {
              return AppCheckbox(
                value: isChecked,
                title: 'Remember Routine',
                onChanged: (val) => setState(() => isChecked = val),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Remember Routine'), findsOneWidget);
      await tester.tap(find.text('Remember Routine'));
      await tester.pumpAndSettle();
      expect(isChecked, isTrue);
    });

    testWidgets('AppSwitch toggles and renders properly', (tester) async {
      bool isToggled = false;

      await tester.pumpWidget(
        createLocalizedTestWidget(
          child: StatefulBuilder(
            builder: (context, setState) {
              return AppSwitch(
                value: isToggled,
                title: 'Keep Screen Awake',
                onChanged: (val) => setState(() => isToggled = val),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Keep Screen Awake'), findsOneWidget);
      await tester.tap(find.text('Keep Screen Awake'));
      await tester.pumpAndSettle();
      expect(isToggled, isTrue);
    });

    testWidgets('SearchPage loads suggestions dynamically via SearchBloc and populates input on tap', (tester) async {
      final fakeRepo = FakeLibraryRepository();
      final searchBloc = SearchBloc(
        getSearchSuggestionsUseCase: GetSearchSuggestionsUseCase(fakeRepo),
        searchWorksUseCase: SearchWorksUseCase(fakeRepo),
        getWorksUseCase: GetWorksUseCase(fakeRepo),
      );

      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: BlocProvider<SearchBloc>.value(
            value: searchBloc,
            child: const SearchPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Suggestions from API / repo: 'આરતી', 'સ્તોત્ર', 'ચાલીસા'
      expect(find.byType(ActionChip), findsNWidgets(3));
      expect(find.text('આરતી'), findsOneWidget);
      expect(find.text('સ્તોત્ર'), findsNWidgets(2));

      // Tapping a suggestion chip fills the search field
      await tester.tap(find.text('આરતી'));
      await tester.pumpAndSettle();
      expect(find.text('આરતી'), findsWidgets);
    });

    testWidgets('DeityExplorerPage top family chips update dynamically with localization change', (tester) async {
      final fakeDeityRepo = FakeDeityRepository();
      final deityBloc = DeityBloc(
        getDeitiesUseCase: GetDeitiesUseCase(fakeDeityRepo),
      );

      // Render in Hindi locale
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('hi'),
          child: BlocProvider<DeityBloc>.value(
            value: deityBloc,
            child: const DeityExplorerPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top chips should display Hindi labels with count
      expect(find.textContaining('शैव कुल ('), findsOneWidget);
      expect(find.textContaining('वैष्णव कुल ('), findsOneWidget);
      expect(find.textContaining('शाक्त / देवी ('), findsOneWidget);
      expect(find.textContaining('नवग्रह ('), findsOneWidget);

      // Re-pump with Tamil locale
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('ta'),
          child: BlocProvider<DeityBloc>.value(
            value: deityBloc,
            child: const DeityExplorerPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top chips should display Tamil labels with count
      expect(find.textContaining('சைவ குடும்பம் ('), findsOneWidget);
      expect(find.textContaining('வைணவ குடும்பம் ('), findsOneWidget);

      // Re-pump with English locale
      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('en'),
          child: BlocProvider<DeityBloc>.value(
            value: deityBloc,
            child: const DeityExplorerPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Top chips should display English labels with count
      expect(find.textContaining('Shaiva Family ('), findsOneWidget);
      expect(find.textContaining('Vaishnava Family ('), findsOneWidget);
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

      // Verify spiritual titles
      expect(find.text('ભક્તિ વાણી'), findsOneWidget);
      expect(find.text('B H A K T I   V A N I'), findsOneWidget);
      expect(find.text('॥ ॐ नमः शिवाय ॥'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}

