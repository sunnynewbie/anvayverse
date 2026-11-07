# Graph Report - application  (2026-10-31)

## Corpus Check
- 174 files · ~298,624 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 122 file(s) not represented in the graph (top: .stamp 19, .d 16, .csv 16)

## Summary
- 8909 nodes · 9710 edges · 90 communities (77 shown, 13 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- dart / allStored
- dart / dart
- dart / dart
- Any / Cocoa
- dart / dart
- dart / allWorks
- dart / allWorks
- FocusNode? / FormFieldValidator
- dart / allWorks
- dart / allWorks
- dart / allWorks
- dart / allWorks
- dart / allWorks
- home_page.dart
- FlPluginRegistry / flutter_linux
- yaml / dependencies
- @pragma / dart
- AutomaticKeepAliveClientMixin / Equat...
- dart / appNameEng
- AlignmentGeometry? / double?
- dart / dart
- _ / ApiEndpoints
- LibraryBloc
- dart / AppButtonSize
- package:flutter/material.dart
- dart / Dio get
- dart / dart
- DeityModel / dart
- dart / AppColors
- dart / all
- dart / dart
- Review queue
- int? / dart
- dart / dart
- deity_remote_datasource.dart
- injection.dart
- FlutterViewController / optional
- search_bloc.dart
- dart / categoryCounts
- મારી હુંડી સ્વીકારો મહારાજ રે
- bool get / dart
- class / CupertinoLocalizations
- persistent_mini_player.dart
- dart / dart
- Win32Window
- AppLocalizations / AppLocalizations
- dart_plugin_registrant.dart
- deity_repository_impl.dart
- ગોવિંદો પ્રાણ અમારો
- flutter_windows / _In_
- blocs_localization_test.dart
- DeityBloc
- મેં તો હૃદયમાં ઓળખ્યા રામ
- આજ મારાં નયણાં સફળ થયાં
- હાં રે ચાલો ડાકોર
- dart / bn
- Equatable
- Stanza review (Step 6)
- dart / build
- Scale() / Create()
- Color? / dart
- Point
- library_repository_impl.dart
- dart / WorkStanzaModel
- dart / build
- json / background_color
- NavigationBloc
- README.md
- c28b09d13db8f774926daf7f32449791/dart_build_result.json
- List
- splash_page.dart
- deity_repository_impl.dart
- package:flutter/material.dart
- library_state.dart
- library_local_datasource.dart
- indic_transliterator.dart
- dart / registerPlugins
- failures.dart
- .MessageHandler
- widget_test.dart
- package:flutter_test/flutter_test.dart
- json / build_end
- yaml / include
- kt / MainActivity

## God Nodes (most connected - your core abstractions)
1. `Review queue` - 6954 edges
2. `ReaderBloc` - 35 edges
3. `LibraryBloc` - 31 edges
4. `_` - 29 edges
5. `_` - 27 edges
6. `DeityBloc` - 21 edges
7. `Win32Window` - 21 edges
8. `NavigationBloc` - 20 edges
9. `HomeBloc` - 16 edges
10. `મારી હુંડી સ્વીકારો મહારાજ રે` - 16 edges

## Surprising Connections (you probably didn't know these)
- `FakeApiService` --implements--> `ApiService`  [EXTRACTED]
  test/helpers/test_helper.dart → lib/core/network/api_service.dart
- `TestDeityLocalDataSource` --implements--> `DeityLocalDataSource`  [EXTRACTED]
  test/features/data/api_and_repositories_test.dart → lib/features/deities/data/datasources/deity_local_datasource.dart
- `FakeDeityRepository` --implements--> `DeityRepository`  [EXTRACTED]
  test/helpers/test_helper.dart → lib/features/deities/domain/repositories/deity_repository.dart
- `main` --calls--> `LoadDeitiesEvent`  [EXTRACTED]
  test/features/blocs/blocs_localization_test.dart → lib/features/deities/presentation/bloc/deity_event.dart
- `main` --calls--> `FilterDeityFamilyEvent`  [EXTRACTED]
  test/features/blocs/blocs_localization_test.dart → lib/features/deities/presentation/bloc/deity_event.dart

## Import Cycles
- None detected.

## Communities (90 total, 13 thin omitted)

### Community 0 - "dart / allStored"
Cohesion: 0.02
Nodes (112): allStored, allWorks, apiActive, appName, appNameSub, appTagline, autoScroll, autoScrollBtn (+104 more)

### Community 1 - "dart / dart"
Cohesion: 0.03
Nodes (47): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+39 more)

### Community 2 - "dart / dart"
Cohesion: 0.04
Nodes (42): createLocalizedTestWidget, deities, getAllDeities, getAllWorks, getContentVersions, getDeities, getDeitiesByFamily, getDeityById (+34 more)

### Community 3 - "Any / Cocoa"
Cohesion: 0.06
Nodes (16): Cocoa, Flutter, FlutterMacOS, Foundation, AppDelegate, SceneDelegate, RunnerTests, RegisterGeneratedPlugins() (+8 more)

### Community 4 - "dart / dart"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 5 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 6 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 7 - "FocusNode? / FormFieldValidator"
Cohesion: 0.05
Nodes (35): AppTextField, _AppTextFieldState, autofocus, build, controller, createState, didUpdateWidget, dispose (+27 more)

### Community 8 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 9 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 10 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 11 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 12 - "dart / allWorks"
Cohesion: 0.05
Nodes (39): allWorks, appName, appNameSub, appTagline, autoScroll, autoSync, back, cacheError (+31 more)

### Community 13 - "home_page.dart"
Cohesion: 0.05
Nodes (35): _buildFamilyPills, createState, DeityExplorerPage, wantKeepAlive, _buildCategoriesGrid, _buildSacredQuotePill, createState, HomePage (+27 more)

### Community 14 - "FlPluginRegistry / flutter_linux"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 15 - "yaml / dependencies"
Cohesion: 0.07
Nodes (29): dependencies, cupertino_icons, dio, equatable, flutter, flutter_bloc, flutter_localizations, get_it (+21 more)

### Community 16 - "@pragma / dart"
Cohesion: 0.12
Nodes (12): _autoScrollTimer, build, _buildEndingBenediction, _buildHandsFreeDock, _buildReaderHeader, _buildScriptModeBar, _buildStanzaCard, createState (+4 more)

### Community 17 - "AutomaticKeepAliveClientMixin / Equat..."
Cohesion: 0.15
Nodes (23): _buildHeroCard, _buildMasterStotrasSection, libraryRepository, ReaderBloc, AdjustFontSizeEvent, delta, index, mode (+15 more)

### Community 18 - "dart / appNameEng"
Cohesion: 0.07
Nodes (28): appNameEng, appNameGu, AppStrings, appTagline, eveningSandhya, morningPrabhat, offlineReady, recite (+20 more)

### Community 19 - "AlignmentGeometry? / double?"
Cohesion: 0.07
Nodes (23): alignment, alt, AppContainerVariant, borderColor, borderRadius, borderWidth, build, card (+15 more)

### Community 20 - "dart / dart"
Cohesion: 0.09
Nodes (15): build, CustomErrorWidget, details, _restartApp, activeTab, build, _buildTabItem, FigmaBottomNavTray (+7 more)

### Community 21 - "_ / ApiEndpoints"
Cohesion: 0.08
Nodes (25): _, ApiEndpoints, contentVersions, deities, deityById, deityRawSources, formById, formRawSources (+17 more)

### Community 22 - "LibraryBloc"
Cohesion: 0.13
Nodes (23): _DeityExplorerPageState, _HomePageState, getWorksUseCase, LibraryBloc, searchWorksUseCase, categoryId, deityId, FilterByDeityEvent (+15 more)

### Community 23 - "dart / AppButtonSize"
Cohesion: 0.08
Nodes (23): AppButtonSize, AppButtonVariant, build, destructive, _getBackgroundColor, _getBorderSide, _getFontSize, _getForegroundColor (+15 more)

### Community 24 - "package:flutter/material.dart"
Cohesion: 0.09
Nodes (24): _kPrefLocaleKey, LocaleBloc, ChangeLocaleEvent, LoadSavedLocaleEvent, LocaleEvent, apiService, _onLoadContentVersion, SettingsBloc (+16 more)

### Community 25 - "dart / Dio get"
Cohesion: 0.06
Nodes (27): ApiService, ApiServiceImpl, _dio, dioClient, getContentVersions, getDeities, getDeityById, getDeityRawSources (+19 more)

### Community 26 - "dart / dart"
Cohesion: 0.08
Nodes (13): _, appRouter, AppRoutes, deities, home, library, niyam, reader (+5 more)

### Community 27 - "DeityModel / dart"
Cohesion: 0.10
Nodes (20): avatarUrl, bn, count, en, family, gu, gujlish, hi (+12 more)

### Community 28 - "dart / AppColors"
Cohesion: 0.09
Nodes (20): AppColors, border, borderAlt, cardAlt, cardSurface, destructive, offlineAmber, onlineSuccess (+12 more)

### Community 29 - "dart / all"
Cohesion: 0.09
Nodes (20): all, AppLocale, bengali, code, english, englishName, findByCode, findByLocale (+12 more)

### Community 30 - "dart / dart"
Cohesion: 0.10
Nodes (18): LibraryRepositoryImpl, getAllWorks, getSearchSuggestions, getWorkBySlug, getWorksByDeity, getWorksByForm, LibraryRepository, searchWorks (+10 more)

### Community 31 - "Review queue"
Cohesion: 0.00
Nodes (6954): 12#8 (`12-8`), Review queue, અ (`a`), અૂ--ૂ (`au-u`), અ! અયેધધ્યાકે કોન છે ઠાકુર તાપર ચમર ઢરાઇ (`a-ayedhadhyake-kona-che-thakura-tapara-chamara-dharai`), અ'કતાલસે' કરકે આચે, નાભિ કમલસે' પ્રીત કરે (`a-katalase-karake-ache-nabhi-kamalase-prita-kare`), અ કનનનસ--ફઝઝ નવાજસાન્યતબણઝનઝ (`a-kanananasa-phajhajha-navajasanyatabanajhanajha`), અ'ખુ વરશે અલ્પ, તેપણુ નહીં સુખ સાગ્યું (`a-khu-varashe-alpa-tepanu-nahim-sukha-sagyum`) (+6946 more)

### Community 32 - "int? / dart"
Cohesion: 0.08
Nodes (20): fromJson, LabelModel, toJson, LabelEntity, authorName, deity, deityId, durationMin (+12 more)

### Community 33 - "dart / dart"
Cohesion: 0.11
Nodes (15): AppTypography, badgeText, cardSubtitle, cardTitle, fontFallbacks, headerSubtitle, headerTitle, heroSubtitle (+7 more)

### Community 34 - "deity_remote_datasource.dart"
Cohesion: 0.29
Nodes (5): apiService, DeityRemoteDataSource, DeityRemoteDataSourceImpl, getDeities, getDeityById

### Community 35 - "injection.dart"
Cohesion: 0.06
Nodes (10): initServiceLocator, sl, body, _buildTopAuspiciousBar, _currentTabFromPath, _getAuspiciousDayBarText, _getTimeGreeting, _routeForTab (+2 more)

### Community 36 - "FlutterViewController / optional"
Cohesion: 0.09
Nodes (5): RegisterPlugins(), FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_

### Community 37 - "search_bloc.dart"
Cohesion: 0.14
Nodes (17): getSearchSuggestionsUseCase, getWorksUseCase, _onClearSearch, _onInitSearch, _onLoadSuggestions, _onSearchQueryChanged, SearchBloc, searchWorksUseCase (+9 more)

### Community 38 - "dart / categoryCounts"
Cohesion: 0.08
Nodes (22): _findFeaturedWorkForDay, _getAuspiciousPrefix, _getDayName, getDeitiesUseCase, _getTimeGreeting, getWorksUseCase, categoryCounts, currentAuspiciousDate (+14 more)

### Community 39 - "મારી હુંડી સ્વીકારો મહારાજ રે"
Cohesion: 0.12
Nodes (16): Stanza 10, Stanza 11, Stanza 12, Stanza 13, Stanza 14, Stanza 15, Stanza 1, Stanza 2 (+8 more)

### Community 40 - "bool get / dart"
Cohesion: 0.16
Nodes (9): data, dataOrNull, Error, failure, failureOrNull, isFailure, isSuccess, Result (+1 more)

### Community 41 - "class / CupertinoLocalizations"
Cohesion: 0.13
Nodes (8): AppLocalizationsDelegate, FallbackCupertinoLocalizationsDelegate, FallbackMaterialLocalizationsDelegate, isSupported, load, shouldReload, _unsupportedLocales, _AppLocalizationsDelegate

### Community 42 - "persistent_mini_player.dart"
Cohesion: 0.20
Nodes (8): build, isPlaying, onTap, onTogglePlay, PersistentMiniPlayer, snippet, titleEng, titleGu

### Community 43 - "dart / dart"
Cohesion: 0.12
Nodes (7): deities, getDeities, getSearchSuggestions, getWorks, main, shouldThrow, works

### Community 44 - "Win32Window"
Cohesion: 0.15
Nodes (7): Size, height, width, Win32Window, child_content_, quit_on_close_, window_handle_

### Community 45 - "AppLocalizations / AppLocalizations"
Cohesion: 0.15
Nodes (12): AppLocalizations, of, AppLocalizations, AppLocalizationsBn, AppLocalizationsEn, AppLocalizationsGu, AppLocalizationsHi, AppLocalizationsMr (+4 more)

### Community 47 - "deity_repository_impl.dart"
Cohesion: 0.16
Nodes (9): DeityRepositoryImpl, DeityRepository, getAllDeities, getDeitiesByFamily, getDeityById, call, GetDeitiesUseCase, repository (+1 more)

### Community 48 - "ગોવિંદો પ્રાણ અમારો"
Cohesion: 0.18
Nodes (11): Stanza 10, Stanza 1, Stanza 2, Stanza 3, Stanza 4, Stanza 5, Stanza 6, Stanza 7 (+3 more)

### Community 49 - "flutter_windows / _In_"
Cohesion: 0.12
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 51 - "DeityBloc"
Cohesion: 0.13
Nodes (25): DeityBloc, getDeitiesUseCase, DeityEvent, FilterDeityFamilyEvent, LoadDeitiesEvent, allDeities, DeityError, DeityInitial (+17 more)

### Community 52 - "મેં તો હૃદયમાં ઓળખ્યા રામ"
Cohesion: 0.20
Nodes (10): Stanza 1, Stanza 2, Stanza 3, Stanza 4, Stanza 5, Stanza 6, Stanza 7, Stanza 8 (+2 more)

### Community 53 - "આજ મારાં નયણાં સફળ થયાં"
Cohesion: 0.22
Nodes (9): Stanza 1, Stanza 2, Stanza 3, Stanza 4, Stanza 5, Stanza 6, Stanza 7, Stanza 8 (+1 more)

### Community 54 - "હાં રે ચાલો ડાકોર"
Cohesion: 0.25
Nodes (8): Stanza 1, Stanza 2, Stanza 3, Stanza 4, Stanza 5, Stanza 6, Stanza 7, હાં રે ચાલો ડાકોર

### Community 55 - "dart / bn"
Cohesion: 0.17
Nodes (11): bn, en, forLocale, gu, gujlish, hi, mr, props (+3 more)

### Community 56 - "Equatable"
Cohesion: 0.06
Nodes (26): fromJson, toJson, WorkModel, WorkEntity, activeWork, copyWith, currentShlokaIndex, errorMessage (+18 more)

### Community 57 - "Stanza review (Step 6)"
Cohesion: 0.40
Nodes (4): Stanza 1, Stanza 2, Stanza review (Step 6), શ્રી રામચંદ્ર કૃપાલુ ભજ મન

### Community 58 - "dart / build"
Cohesion: 0.17
Nodes (11): build, enabled, leading, onChanged, semanticHint, semanticLabel, standalone, subtitle (+3 more)

### Community 59 - "Scale() / Create()"
Cohesion: 0.15
Nodes (7): EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window(), WindowClassRegistrar, class_registered_, WindowClassRegistrar::GetWindowClass(), instance_

### Community 60 - "Color? / dart"
Cohesion: 0.18
Nodes (8): backgroundColor, borderColor, build, icon, onTap, semanticHint, semanticLabel, size

### Community 61 - "Point"
Cohesion: 0.50
Nodes (3): Point, x, y

### Community 62 - "library_repository_impl.dart"
Cohesion: 0.11
Nodes (14): apiService, getSearchSuggestions, getWorkBySlug, getWorks, LibraryRemoteDataSource, LibraryRemoteDataSourceImpl, getAllWorks, getSearchSuggestions (+6 more)

### Community 63 - "dart / WorkStanzaModel"
Cohesion: 0.12
Nodes (11): fromJson, toJson, WorkStanzaModel, iast, isRefrain, label, meaning, order (+3 more)

### Community 64 - "dart / build"
Cohesion: 0.18
Nodes (10): build, enabled, onChanged, semanticHint, semanticLabel, standalone, subtitle, tile (+2 more)

### Community 65 - "json / background_color"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 66 - "NavigationBloc"
Cohesion: 0.12
Nodes (18): build, _buildMainHeader, FigmaScaffold, _buildCategoryTile, _buildDeitiesSection, NavigationBloc, AppTab, ChangeTabEvent (+10 more)

### Community 69 - "c28b09d13db8f774926daf7f32449791/dart_build_result.json"
Cohesion: 0.33
Nodes (5): build_end, build_start, code_assets, data_assets, dependencies

### Community 70 - "List"
Cohesion: 0.08
Nodes (20): AppLocaleItem, locale, props, currentItem, locale, LocaleState, props, family (+12 more)

### Community 71 - "splash_page.dart"
Cohesion: 0.12
Nodes (11): autoNavigate, build, _controller, createState, delay, dispose, _fadeAnimation, _scaleAnimation (+3 more)

### Community 72 - "deity_repository_impl.dart"
Cohesion: 0.12
Nodes (9): DeityModel, fromJson, toJson, getAllDeities, getDeitiesByFamily, getDeityById, localDataSource, remoteDataSource (+1 more)

### Community 73 - "package:flutter/material.dart"
Cohesion: 0.10
Nodes (14): build, FilterPillBar, FilterPillItem, id, items, label, onSelected, selectedId (+6 more)

### Community 74 - "library_state.dart"
Cohesion: 0.21
Nodes (12): allWorks, displayedWorks, LibraryError, LibraryInitial, LibraryLoaded, LibraryLoading, LibraryState, message (+4 more)

### Community 75 - "library_local_datasource.dart"
Cohesion: 0.14
Nodes (12): _cachedDeities, DeityLocalDataSource, DeityLocalDataSourceImpl, getDeities, _cachedWorks, getSearchSuggestions, getWorks, _kPackIds (+4 more)

### Community 76 - "indic_transliterator.dart"
Cohesion: 0.17
Nodes (10): _bengaliBase, _convert, _convertToTamil, _devanagariBase, _gujaratiBase, IndicTransliterator, _isValidTamilCode, _tamilBase (+2 more)

### Community 78 - "failures.dart"
Cohesion: 0.27
Nodes (9): CacheFailure, DeityNotFoundFailure, Failure, localizedMessage, message, NotFoundFailure, props, ServerFailure (+1 more)

### Community 82 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.18
Nodes (3): main, main, main

### Community 83 - "json / build_end"
Cohesion: 0.33
Nodes (5): build_end, build_start, code_assets, data_assets, dependencies

### Community 87 - "yaml / include"
Cohesion: 0.50
Nodes (3): include, linter, rules

## Knowledge Gaps
- **1115 isolated node(s):** `registrar`, `registerPlugins`, `AppColors`, `pearlSurface`, `cardSurface` (+1110 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 8390 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **13 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_` connect `dart / dart` to `package:flutter/material.dart`, `package:flutter/material.dart`, `home_page.dart`?**
  _High betweenness centrality (0.004) - this node is a cross-community bridge._
- **What connects `registrar`, `registerPlugins`, `AppColors` to the rest of the system?**
  _1115 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `dart / allStored` be split into smaller, more focused modules?**
  _Cohesion score 0.017699115044247787 - nodes in this community are weakly interconnected._
- **Why does `WorkStanzaEntity` connect `dart / WorkStanzaModel` to `Equatable`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Should `dart / dart` be split into smaller, more focused modules?**
  _Cohesion score 0.034482758620689655 - nodes in this community are weakly interconnected._
- **Should `dart / dart` be split into smaller, more focused modules?**
  _Cohesion score 0.041666666666666664 - nodes in this community are weakly interconnected._
- **Should `Any / Cocoa` be split into smaller, more focused modules?**
  _Cohesion score 0.05807200929152149 - nodes in this community are weakly interconnected._