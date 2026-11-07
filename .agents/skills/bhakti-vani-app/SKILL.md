---
name: bhakti-vani-app
description: >-
  Standard development workflow and architectural rules for the Bhakti Vani Flutter mobile application.
  Enforces Flutter Clean Architecture with BLoC, production-grade accessibility semantics in Gujarati and English,
  high reusability across pages, and strict alignment with the verified Figma design system.
---

# Bhakti Vani — Flutter Clean Architecture & BLoC Standard Runbook

This skill outlines the strict architectural standards, accessibility rules, BLoC state management conventions, and UI reusability patterns for developing the **Bhakti Vani** Flutter client.

---

## 1. Architectural Foundations (Clean Architecture + BLoC)

Every feature in the app must follow the 3-layer Clean Architecture pattern:

```text
lib/features/<feature_name>/
├── domain/                     # Pure Dart, zero Flutter dependencies
│   ├── entities/               # Immutable business models (Equatable)
│   ├── repositories/           # Abstract repository contracts
│   └── usecases/               # Single-responsibility business actions
├── data/                       # Data retrieval, mapping, caching
│   ├── models/                 # DTOs with fromJson/toJson extending entities
│   ├── datasources/            # Local (Offline packs/Hive) and Remote (Express API)
│   └── repositories/           # Concrete implementation of domain repositories
└── presentation/               # UI, Widgets, State Management
    ├── bloc/                   # Feature Bloc, Events, States (immutable, distinct)
    ├── pages/                  # Route-level screens (scaffolding only)
    └── widgets/                # Highly reusable, encapsulated presentation components
```

### Core Architecture Rules:
1. **Domain Independence**: The `domain/` layer must NEVER import Flutter UI libraries (`flutter/material.dart`, etc.) or data libraries (`dio`, `hive`).
2. **Immutability & Value Equality**: All States, Events, Entities, and Value Objects must extend `Equatable` or use `@immutable`.
3. **Dependency Injection**: All dependencies are registered and resolved using `GetIt` (`core/di/injection.dart`). Never instantiate repositories or data sources directly in widgets.
4. **Error Handling**: Use typed `Result<T>` or `Either<Failure, T>` return types from use cases and repositories. Never leak uncaught exceptions into the UI layer.

---

## 2. Accessibility & Semantics Mandate (100% Compliant)

Every interactive and informational UI element must be accessible to visually impaired and senior devotees using screen readers (TalkBack on Android, VoiceOver on iOS):

1. **Wrap Meaningful Elements in `Semantics`**:
   - Every button must specify `button: true`, `label: ...`, and `hint: ...`.
   - Provide dual-script semantic announcements: e.g. `Semantics(label: 'શિવ તાંડવ સ્તોત્રમ્, Shiv Tandav Stotram', hint: 'પાઠ શરૂ કરવા માટે ડબલ ટેપ કરો, Double tap to start recitation')`.
2. **Exclude Decorative Elements**:
   - Icons, divider lines, and decorative borders that do not convey distinct content must be marked with `ExcludeSemantics()`.
3. **Touch Targets**:
   - Minimum interactive touch target size of **48x48 dp** for all buttons, tab items, and icons.
4. **Dynamic Font Scaling**:
   - Respect system text scale factor while supporting the in-app `A- / A+` font size stepper (range: 16pt to 30pt).
   - Ensure Gujarati complex ligatures (જોડાક્ષર) never truncate vertically (`lineHeight` ≥ 1.5).

---

## 3. Page & Component Reusability Standards

To prevent code duplication, pages must compose shared core components:

| Reusable Component | Purpose | Location |
|---|---|---|
| `FigmaScaffold` | Universal page container with auspicious top bar, persistent mini player, and 5-tab tray | `core/widgets/figma_scaffold.dart` |
| `FigmaBottomNavTray` | Exact 5-tab design tray (`ગૃહ`, `દેવ દર્શન`, `સંગ્રહ`, `નિત્ય નિયમ`, `શોધો`) | `core/widgets/figma_bottom_nav_tray.dart` |
| `PersistentMiniPlayer` | Docked active chanting preview bar floating above the nav tray | `core/widgets/persistent_mini_player.dart` |
| `WorkCardTile` | Standard devotional work item card used in Home, Library, Search, and Nitya Niyam | `shared/widgets/work_card_tile.dart` |
| `DeityAvatarTile` | Circular/card deity item supporting `NEW` badges and child-counts | `shared/widgets/deity_avatar_tile.dart` |
| `FilterPillBar` | Horizontal scrollable chip selector for categories and deity families | `shared/widgets/filter_pill_bar.dart` |
| `StanzaCard` | Renders sacred stanzas with reactive toggle between Gujarati, Dual, and English scripts | `features/reader/presentation/widgets/stanza_card.dart` |
| `HandsFreeScrollDock` | Floating reader dock with Auto-Scroll tempo, font size stepper, and shloka counter | `features/reader/presentation/widgets/hands_free_scroll_dock.dart` |

---

## 4. Figma Design System & Palette Tokens

All colors and measurements must strictly follow the Figma file (`x0typ2oXXazOnrOuxvzpOE`):

- **Background Canvas**: `AppColors.pearlSurface = Color(0xFFFFF8F4)`
- **Card Surface**: `AppColors.cardSurface = Color(0xFFFFFFFF)` / `AppColors.cardAlt = Color(0xFFFAF4EF)`
- **Sacred Saffron Accent**: `AppColors.saffron = Color(0xFF964400)`
- **Deep Temple Crimson**: `AppColors.templeMaroon = Color(0xFF7E191B)`
- **Borders & Dividers**: `AppColors.border = Color(0xFFEFE4DC)`
- **Primary Text**: `AppColors.textPrimary = Color(0xFF211915)`
- **Secondary Text**: `AppColors.textSecondary = Color(0xFF574237)`
- **Muted Label Text**: `AppColors.textMuted = Color(0xFF8C7063)`

---

## 5. Verification & Testing

Every Flutter feature must pass:
1. `flutter analyze`: Zero warnings, zero errors.
2. `flutter test`: Unit tests for BLoCs, UseCases, and Repositories.
3. Semantics test: Ensure `tester.getSemantics()` resolves all critical interactive labels.

