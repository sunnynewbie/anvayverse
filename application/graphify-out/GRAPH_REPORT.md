# Graph Report - application  (2026-11-09)

## Corpus Check
- 230 files · ~96,320 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 60 file(s) not represented in the graph (top: .xml 8, .xcconfig 8, .arb 8)

## Summary
- 2795 nodes · 4131 edges · 153 communities (109 shown, 44 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 21 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `38504bcf`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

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
- figma_bottom_nav_tray.dart
- FlPluginRegistry / flutter_linux
- yaml / dependencies
- TestTier1FeatureCoverage
- AutomaticKeepAliveClientMixin / Equat...
- dart / appNameEng
- app_checkbox.dart
- search_bloc.dart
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
- katha_reader_bloc.dart
- KathaBookmarkBloc
- dart / dart
- home_page.dart
- injection.dart
- FlutterViewController / optional
- home_state.dart
- katha_report_page.dart
- katha_universe_detail_page.dart
- bool get / dart
- class / CupertinoLocalizations
- TestTier2BoundaryAndCornerCases
- dart / dart
- package:flutter/material.dart
- ../../core/constants/app_colors.dart
- sacred_pooja_reader_page.dart
- KathaHomeBloc
- accessible_icon_button.dart
- flutter_windows / _In_
- blocs_localization_test.dart
- DeityBloc
- katha_reader_dock.dart
- story.dart
- katha_bookmarks_page.dart
- universe.dart
- work_entity.dart
- katha_unit_test.dart
- Equatable
- win32_window.cpp
- segment.dart
- main.dart
- library_repository_impl.dart
- source.dart
- PipelineDataLoader
- json / background_color
- NavigationBloc
- README.md
- katha_repository_impl.dart
- KathaRepository
- deity_state.dart
- deity_repository_impl.dart
- work_stanza_entity.dart
- reading_position.dart
- library_local_datasource.dart
- indic_transliterator.dart
- AppLocalizations
- bookmark.dart
- .MessageHandler
- resolve_project_dir
- test_classical_devotional_pipeline.py
- app_container.dart
- home_bloc.dart
- app_analytics_service.dart
- katha_local_datasource.dart
- report.dart
- yaml / include
- katha_repository.dart
- kt / MainActivity
- privacy_policy_page.dart
- dio_client.dart
- app_switch.dart
- katha_reader_page.dart
- figma_scaffold.dart
- label_entity.dart
- search_state.dart
- List
- katha_mock_data.dart
- failures.dart
- persistent_mini_player.dart
- settings_state.dart
- widget_test.dart
- library_remote_datasource.dart
- katha_report_page.dart
- deity_remote_datasource.dart
- katha_bookmark_usecase.dart
- get_katha_home_usecase.dart
- library_repository.dart
- library_state.dart
- submit_katha_report_usecase.dart
- Point
- language_settings_page.dart
- katha_bookmark_state.dart
- filter_pill_bar.dart
- katha_continue_reading_card.dart
- katha_bookmark_bloc.dart
- AppTextField
- package:flutter_test/flutter_test.dart
- ../../../../core/utils/result.dart
- Win32Window
- AdversarialStressTest
- windows/flutter/generated_plugin_registrant.h
- LocaleBloc

## God Nodes (most connected - your core abstractions)
1. `_` - 49 edges
2. `LocaleBloc` - 44 edges
3. `TestTier1FeatureCoverage` - 43 edges
4. `ReaderBloc` - 38 edges
5. `LibraryBloc` - 31 edges
6. `_` - 29 edges
7. `AdversarialStressTest` - 27 edges
8. `TestTier2BoundaryAndCornerCases` - 25 edges
9. `DeityBloc` - 21 edges
10. `Win32Window` - 21 edges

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

## Communities (153 total, 44 thin omitted)

### Community 0 - "dart / allStored"
Cohesion: 0.01
Nodes (183): allStored, allWorks, apiActive, appName, appNameSub, appTagline, autoScroll, autoScrollBtn (+175 more)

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
Nodes (33): autofocus, build, controller, createState, didUpdateWidget, dispose, _effectiveController, enabled (+25 more)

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

### Community 13 - "figma_bottom_nav_tray.dart"
Cohesion: 0.13
Nodes (9): build, CustomErrorWidget, details, _restartApp, activeTab, build, _buildTabItem, FigmaBottomNavTray (+1 more)

### Community 14 - "FlPluginRegistry / flutter_linux"
Cohesion: 0.09
Nodes (14): fl_register_plugins(), main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line() (+6 more)

### Community 15 - "yaml / dependencies"
Cohesion: 0.06
Nodes (32): dependencies, crypto, cupertino_icons, dio, encrypt, equatable, flutter, flutter_bloc (+24 more)

### Community 17 - "AutomaticKeepAliveClientMixin / Equat..."
Cohesion: 0.14
Nodes (27): _buildHeroCard, _buildMasterStotrasSection, analyticsService, libraryRepository, ReaderBloc, AdjustFontSizeEvent, ClearActiveWorkEvent, delta (+19 more)

### Community 18 - "dart / appNameEng"
Cohesion: 0.07
Nodes (28): appNameEng, appNameGu, AppStrings, appTagline, eveningSandhya, morningPrabhat, offlineReady, recite (+20 more)

### Community 19 - "app_checkbox.dart"
Cohesion: 0.17
Nodes (11): AppCheckbox, build, enabled, onChanged, semanticHint, semanticLabel, standalone, subtitle (+3 more)

### Community 20 - "search_bloc.dart"
Cohesion: 0.14
Nodes (17): getSearchSuggestionsUseCase, getWorksUseCase, _onClearSearch, _onInitSearch, _onLoadSuggestions, _onSearchQueryChanged, SearchBloc, searchWorksUseCase (+9 more)

### Community 21 - "_ / ApiEndpoints"
Cohesion: 0.07
Nodes (27): _, ApiEndpoints, contentVersions, deities, deityById, deityRawSources, events, formById (+19 more)

### Community 22 - "LibraryBloc"
Cohesion: 0.13
Nodes (20): getWorksUseCase, LibraryBloc, searchWorksUseCase, categoryId, deityId, FilterCategoryEvent, initialCategory, initialDeityId (+12 more)

### Community 23 - "dart / AppButtonSize"
Cohesion: 0.08
Nodes (23): AppButtonSize, AppButtonVariant, build, destructive, _getBackgroundColor, _getBorderSide, _getFontSize, _getForegroundColor (+15 more)

### Community 24 - "package:flutter/material.dart"
Cohesion: 0.24
Nodes (14): ChangeLocaleEvent, apiService, _onLoadContentVersion, SettingsBloc, LoadContentVersionEvent, props, SettingsEvent, ToggleSettingsAutoScrollEvent (+6 more)

### Community 25 - "dart / Dio get"
Cohesion: 0.08
Nodes (23): ApiService, ApiServiceImpl, _dio, dioClient, getContentVersions, getDeities, getDeityById, getDeityRawSources (+15 more)

### Community 26 - "dart / dart"
Cohesion: 0.04
Nodes (23): _, appRouter, AppRoutes, deities, home, katha, kathaBookmarks, kathaExplore (+15 more)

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
Cohesion: 0.14
Nodes (12): LibraryRepositoryImpl, LibraryRepository, call, GetSearchSuggestionsUseCase, repository, call, GetWorksUseCase, repository (+4 more)

### Community 31 - "katha_reader_bloc.dart"
Cohesion: 0.07
Nodes (39): bookmarkUseCase, getKathaFeedUseCase, getKathaStoryUseCase, KathaReaderBloc, _onBookmarkCurrentSegment, _onChangeLanguage, _onStartReader, _onStepFontSize (+31 more)

### Community 32 - "KathaBookmarkBloc"
Cohesion: 0.25
Nodes (12): KathaBookmark, KathaBookmarkBloc, AddKathaBookmarkEvent, bookmark, bookmarkId, KathaBookmarkEvent, LoadKathaBookmarksEvent, props (+4 more)

### Community 33 - "dart / dart"
Cohesion: 0.11
Nodes (15): AppTypography, badgeText, cardSubtitle, cardTitle, fontFallbacks, headerSubtitle, headerTitle, heroSubtitle (+7 more)

### Community 34 - "home_page.dart"
Cohesion: 0.06
Nodes (27): _buildFamilyPills, createState, DeityExplorerPage, wantKeepAlive, _buildCategoriesGrid, _buildSacredQuotePill, createState, wantKeepAlive (+19 more)

### Community 36 - "FlutterViewController / optional"
Cohesion: 0.12
Nodes (4): FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_

### Community 37 - "home_state.dart"
Cohesion: 0.15
Nodes (16): categoryCounts, currentAuspiciousDate, deities, featuredDayBadge, featuredWork, HomeError, HomeInitial, HomeLoaded (+8 more)

### Community 38 - "katha_report_page.dart"
Cohesion: 0.15
Nodes (15): KathaReportBloc, _onSubmitReport, submitReportUseCase, SubmitReportEvent, KathaReportError, KathaReportInitial, KathaReportState, KathaReportSubmitting (+7 more)

### Community 39 - "katha_universe_detail_page.dart"
Cohesion: 0.15
Nodes (16): GetKathaUniverseUseCase, getKathaUniverseUseCase, KathaUniverseBloc, _onLoadUniverse, KathaUniverseEvent, LoadKathaUniverseEvent, details, KathaUniverseError (+8 more)

### Community 40 - "bool get / dart"
Cohesion: 0.16
Nodes (9): data, dataOrNull, Error, failure, failureOrNull, isFailure, isSuccess, Result (+1 more)

### Community 41 - "class / CupertinoLocalizations"
Cohesion: 0.13
Nodes (8): AppLocalizationsDelegate, FallbackCupertinoLocalizationsDelegate, FallbackMaterialLocalizationsDelegate, isSupported, load, shouldReload, _unsupportedLocales, _AppLocalizationsDelegate

### Community 43 - "dart / dart"
Cohesion: 0.12
Nodes (7): deities, getDeities, getSearchSuggestions, getWorks, main, shouldThrow, works

### Community 44 - "package:flutter/material.dart"
Cohesion: 0.08
Nodes (23): LocaleBloc, createState, build, createState, dispose, initState, KathaSearchPage, _KathaSearchPageState (+15 more)

### Community 45 - "../../core/constants/app_colors.dart"
Cohesion: 0.07
Nodes (22): KathaContentBlock, KathaStory, block, build, fontSize, activeLanguage, build, KathaStoryCard (+14 more)

### Community 46 - "sacred_pooja_reader_page.dart"
Cohesion: 0.06
Nodes (21): _autoScrollTimer, _buildEndingBenediction, _buildHandsFreeDock, _buildReaderHeader, _buildScriptModeBar, _buildStanzaCard, createState, dispose (+13 more)

### Community 47 - "KathaHomeBloc"
Cohesion: 0.11
Nodes (20): GetKathaHomeUseCase, getKathaHomeUseCase, KathaHomeBloc, _onLoadHome, KathaHomeEvent, LoadKathaHomeEvent, props, data (+12 more)

### Community 48 - "accessible_icon_button.dart"
Cohesion: 0.18
Nodes (9): AccessibleIconButton, backgroundColor, borderColor, build, icon, onTap, semanticHint, semanticLabel (+1 more)

### Community 49 - "flutter_windows / _In_"
Cohesion: 0.17
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 51 - "DeityBloc"
Cohesion: 0.20
Nodes (17): DeityBloc, getDeitiesUseCase, DeityEvent, FilterDeityFamilyEvent, LoadDeitiesEvent, build, _DeityExplorerPageState, initState (+9 more)

### Community 52 - "katha_reader_dock.dart"
Cohesion: 0.07
Nodes (25): KathaSourcesPage, actions, KathaAppBar, onBack, preferredSize, subtitle, title, KathaContentBlockWidget (+17 more)

### Community 53 - "story.dart"
Cohesion: 0.09
Nodes (22): contentVersion, coverAssetUrl, displayOrder, getIntroduction, getRetellingNote, getTitle, id, introductionEn (+14 more)

### Community 54 - "katha_bookmarks_page.dart"
Cohesion: 0.11
Nodes (12): HomePage, _buildEmptyState, createState, dispose, KathaBookmarksPage, _tabController, KathaHomePage, KathaReaderPage (+4 more)

### Community 55 - "universe.dart"
Cohesion: 0.10
Nodes (19): coverAssetUrl, displayOrder, getLongDescription, getShortDescription, getTitle, id, longDescriptionEn, longDescriptionGu (+11 more)

### Community 56 - "work_entity.dart"
Cohesion: 0.08
Nodes (20): fromJson, LabelModel, toJson, LabelEntity, authorName, deity, deityId, durationMin (+12 more)

### Community 57 - "katha_unit_test.dart"
Cohesion: 0.12
Nodes (3): localDataSource, main, repository

### Community 58 - "Equatable"
Cohesion: 0.11
Nodes (14): fromJson, toJson, WorkModel, WorkEntity, activeWork, copyWith, currentShlokaIndex, errorMessage (+6 more)

### Community 59 - "win32_window.cpp"
Cohesion: 0.14
Nodes (7): EnableNonClientDpiScaling, Scale(), Win32Window::Win32Window(), WindowClassRegistrar, class_registered_, WindowClassRegistrar::GetWindowClass(), instance_

### Community 60 - "segment.dart"
Cohesion: 0.11
Nodes (15): canonicalSegmentKey, displayOrder, getBlocksForLanguage, getTitle, id, KathaSegment, localizedBlocks, props (+7 more)

### Community 62 - "library_repository_impl.dart"
Cohesion: 0.14
Nodes (10): _cachedAllWorks, _cachedWorkBySlug, getAllWorks, getSearchSuggestions, getWorkBySlug, getWorksByDeity, getWorksByForm, localDataSource (+2 more)

### Community 63 - "source.dart"
Cohesion: 0.12
Nodes (15): edition, id, licenceName, licenceUrl, notes, passageReference, props, publicationYear (+7 more)

### Community 65 - "json / background_color"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 66 - "NavigationBloc"
Cohesion: 0.11
Nodes (19): build, _buildMainHeader, FigmaScaffold, _buildCategoryTile, _buildDeitiesSection, _handleBack, NavigationBloc, AppTab (+11 more)

### Community 69 - "katha_repository_impl.dart"
Cohesion: 0.12
Nodes (13): addBookmark, getBookmarks, getReadingPositions, getStories, getStory, getStoryFeed, getUniverse, getUniverses (+5 more)

### Community 70 - "KathaRepository"
Cohesion: 0.13
Nodes (14): KathaRepositoryImpl, KathaUniverse, KathaRepository, call, GetKathaStoryUseCase, repository, call, KathaUniverseDetails (+6 more)

### Community 71 - "deity_state.dart"
Cohesion: 0.21
Nodes (11): allDeities, DeityError, DeityInitial, DeityLoaded, DeityLoading, DeityState, displayedDeities, familyCounts (+3 more)

### Community 72 - "deity_repository_impl.dart"
Cohesion: 0.13
Nodes (8): fromJson, toJson, _cachedDeities, getAllDeities, getDeitiesByFamily, getDeityById, localDataSource, remoteDataSource

### Community 73 - "work_stanza_entity.dart"
Cohesion: 0.12
Nodes (12): fromJson, toJson, WorkStanzaModel, iast, isRefrain, label, meaning, order (+4 more)

### Community 74 - "reading_position.dart"
Cohesion: 0.13
Nodes (13): blockId, languageCode, progress, props, scrollOffset, segmentId, segmentIndex, storyId (+5 more)

### Community 75 - "library_local_datasource.dart"
Cohesion: 0.14
Nodes (12): _cachedDeities, DeityLocalDataSource, DeityLocalDataSourceImpl, getDeities, _cachedWorks, getSearchSuggestions, getWorks, _kPackIds (+4 more)

### Community 76 - "indic_transliterator.dart"
Cohesion: 0.17
Nodes (10): _bengaliBase, _convert, _convertToTamil, _devanagariBase, _gujaratiBase, IndicTransliterator, _isValidTamilCode, _tamilBase (+2 more)

### Community 77 - "AppLocalizations"
Cohesion: 0.15
Nodes (12): AppLocalizations, of, AppLocalizations, AppLocalizationsBn, AppLocalizationsEn, AppLocalizationsGu, AppLocalizationsHi, AppLocalizationsMr (+4 more)

### Community 78 - "bookmark.dart"
Cohesion: 0.15
Nodes (11): createdAt, id, KathaBookmarkType, props, segmentId, segmentTitle, snippet, storyId (+3 more)

### Community 81 - "test_classical_devotional_pipeline.py"
Cohesion: 0.07
Nodes (5): main(), run_all_tests(), create_suite(), TestTier3CrossFeatureCombinations, TestTier4RealWorldWorkloads

### Community 82 - "app_container.dart"
Cohesion: 0.07
Nodes (23): alignment, alt, AppContainerVariant, borderColor, borderRadius, borderWidth, build, card (+15 more)

### Community 83 - "home_bloc.dart"
Cohesion: 0.17
Nodes (6): _findFeaturedWorkForDay, _getAuspiciousPrefix, _getDayName, getDeitiesUseCase, _getTimeGreeting, getWorksUseCase

### Community 84 - "app_analytics_service.dart"
Cohesion: 0.11
Nodes (13): AppAnalyticsService, AppAnalyticsServiceImpl, _detectPlatform, dioClient, initSessionAndCheckFirstInstall, _kPrefFirstInstallLogged, trackEvent, trackLanguageChange (+5 more)

### Community 85 - "katha_local_datasource.dart"
Cohesion: 0.17
Nodes (11): addBookmark, getBookmarks, getReadingPositions, KathaLocalDataSource, KathaLocalDataSourceImpl, _keyBookmarks, _keyPositions, _keyReports (+3 more)

### Community 86 - "report.dart"
Cohesion: 0.17
Nodes (12): category, createdAt, description, getDisplayName, id, KathaReportCategory, KathaReportCategoryExtension, languageCode (+4 more)

### Community 87 - "yaml / include"
Cohesion: 0.50
Nodes (3): include, linter, rules

### Community 88 - "katha_repository.dart"
Cohesion: 0.11
Nodes (15): addBookmark, getBookmarks, getReadingPositions, getStories, getStory, getStoryFeed, getUniverse, getUniverses (+7 more)

### Community 95 - "privacy_policy_page.dart"
Cohesion: 0.15
Nodes (12): build, _buildContactCard, _buildDataManagementCard, _buildDataSafetyCard, _buildDetailRow, _buildHeroPledgeCard, _buildLegalActionRow, _buildLegalAttributionCard (+4 more)

### Community 96 - "dio_client.dart"
Cohesion: 0.17
Nodes (5): _configureSecurityAdapter, dio, _initInterceptors, setLanguage, shieldClient

### Community 97 - "app_switch.dart"
Cohesion: 0.15
Nodes (12): AppSwitch, build, enabled, leading, onChanged, semanticHint, semanticLabel, standalone (+4 more)

### Community 98 - "katha_reader_page.dart"
Cohesion: 0.17
Nodes (5): _buildStoryEndScreen, createState, dispose, _scrollController, storyId

### Community 99 - "figma_scaffold.dart"
Cohesion: 0.17
Nodes (6): body, _buildTopAuspiciousBar, _currentTabFromPath, _getAuspiciousDayBarText, _getTimeGreeting, _routeForTab

### Community 100 - "label_entity.dart"
Cohesion: 0.17
Nodes (11): bn, en, forLocale, gu, gujlish, hi, mr, props (+3 more)

### Community 101 - "search_state.dart"
Cohesion: 0.17
Nodes (10): allWorks, copyWith, errorMessage, isLoadingSuggestions, props, query, searchResults, SearchStatus (+2 more)

### Community 102 - "List"
Cohesion: 0.10
Nodes (17): family, languageCode, props, languageCode, props, altText, assetId, assetUrl (+9 more)

### Community 103 - "katha_mock_data.dart"
Cohesion: 0.22
Nodes (5): KathaMockData, segmentsByStoryId, stories, universes, valmikiRamayanaSources

### Community 104 - "failures.dart"
Cohesion: 0.31
Nodes (9): CacheFailure, DeityNotFoundFailure, Failure, localizedMessage, message, NotFoundFailure, props, ServerFailure (+1 more)

### Community 105 - "persistent_mini_player.dart"
Cohesion: 0.20
Nodes (9): build, isPlaying, onClear, onTap, onTogglePlay, PersistentMiniPlayer, snippet, titleEng (+1 more)

### Community 106 - "settings_state.dart"
Cohesion: 0.22
Nodes (8): autoScroll, autoSync, copyWith, isLoadingVersion, keepAwake, props, SettingsState, versionData

### Community 108 - "library_remote_datasource.dart"
Cohesion: 0.29
Nodes (6): apiService, getSearchSuggestions, getWorkBySlug, getWorks, LibraryRemoteDataSource, LibraryRemoteDataSourceImpl

### Community 109 - "katha_report_page.dart"
Cohesion: 0.10
Nodes (14): _buildKathaBannerCard, _handleBack, _handleBack, _handleBack, createState, _descController, dispose, _handleBack (+6 more)

### Community 110 - "deity_remote_datasource.dart"
Cohesion: 0.29
Nodes (5): apiService, DeityRemoteDataSource, DeityRemoteDataSourceImpl, getDeities, getDeityById

### Community 111 - "katha_bookmark_usecase.dart"
Cohesion: 0.29
Nodes (5): addBookmark, getBookmarks, KathaBookmarkUseCase, removeBookmark, repository

### Community 112 - "get_katha_home_usecase.dart"
Cohesion: 0.15
Nodes (9): call, continueReading, KathaHomeData, repository, universes, getReadingPositions, KathaReadingPositionUseCase, repository (+1 more)

### Community 113 - "library_repository.dart"
Cohesion: 0.29
Nodes (6): getAllWorks, getSearchSuggestions, getWorkBySlug, getWorksByDeity, getWorksByForm, searchWorks

### Community 114 - "library_state.dart"
Cohesion: 0.21
Nodes (12): allWorks, displayedWorks, LibraryError, LibraryInitial, LibraryLoaded, LibraryLoading, LibraryState, message (+4 more)

### Community 116 - "submit_katha_report_usecase.dart"
Cohesion: 0.40
Nodes (3): call, repository, SubmitKathaReportUseCase

### Community 117 - "Point"
Cohesion: 0.21
Nodes (6): Point, x, y, Size, height, width

### Community 118 - "language_settings_page.dart"
Cohesion: 0.20
Nodes (6): _buildLanguageTile, _buildScriptOption, createState, initState, settingsBloc, wantKeepAlive

### Community 119 - "katha_bookmark_state.dart"
Cohesion: 0.29
Nodes (9): KathaBookmarkError, KathaBookmarkInitial, KathaBookmarkLoaded, KathaBookmarkLoading, KathaBookmarkState, message, props, segmentBookmarks (+1 more)

### Community 120 - "filter_pill_bar.dart"
Cohesion: 0.20
Nodes (8): build, FilterPillBar, FilterPillItem, id, items, label, onSelected, selectedId

### Community 121 - "katha_continue_reading_card.dart"
Cohesion: 0.25
Nodes (5): KathaReadingPosition, build, KathaContinueReadingCard, onResume, position

### Community 123 - "katha_bookmark_bloc.dart"
Cohesion: 0.25
Nodes (4): bookmarkUseCase, _onAddBookmark, _onLoadBookmarks, _onRemoveBookmark

### Community 127 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.12
Nodes (4): main, main, main, main

### Community 130 - "../../../../core/utils/result.dart"
Cohesion: 0.16
Nodes (9): DeityRepositoryImpl, DeityRepository, getAllDeities, getDeitiesByFamily, getDeityById, call, GetDeitiesUseCase, repository (+1 more)

### Community 131 - "Win32Window"
Cohesion: 0.21
Nodes (4): Win32Window, child_content_, quit_on_close_, window_handle_

### Community 144 - "LocaleBloc"
Cohesion: 0.09
Nodes (18): AppLocaleItem, LoadSavedLocaleEvent, locale, LocaleEvent, props, currentItem, locale, LocaleState (+10 more)

## Knowledge Gaps
- **1514 isolated node(s):** `_kPrefFirstInstallLogged`, `dioClient`, `initSessionAndCheckFirstInstall`, `trackEvent`, `trackWorkView` (+1509 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1959 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **44 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_` connect `dart / dart` to `package:flutter/material.dart`, `../../core/constants/app_colors.dart`, `app_analytics_service.dart`?**
  _High betweenness centrality (0.026) - this node is a cross-community bridge._
- **What connects `_kPrefFirstInstallLogged`, `dioClient`, `initSessionAndCheckFirstInstall` to the rest of the system?**
  _1514 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `dart / allStored` be split into smaller, more focused modules?**
  _Cohesion score 0.010869565217391304 - nodes in this community are weakly interconnected._
- **Why does `Win32Window` connect `Win32Window` to `FlutterViewController / optional`, `.MessageHandler`, `Point`, `flutter_window.h`, `win32_window.cpp`?**
  _High betweenness centrality (0.017) - this node is a cross-community bridge._
- **Should `dart / dart` be split into smaller, more focused modules?**
  _Cohesion score 0.034482758620689655 - nodes in this community are weakly interconnected._
- **Why does `KathaReaderBloc` connect `katha_reader_bloc.dart` to `DeityBloc`, `katha_reader_page.dart`, `injection.dart`, `main.dart`?**
  _High betweenness centrality (0.015) - this node is a cross-community bridge._
- **Should `dart / dart` be split into smaller, more focused modules?**
  _Cohesion score 0.041666666666666664 - nodes in this community are weakly interconnected._