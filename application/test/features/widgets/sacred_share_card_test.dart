import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/features/reader/presentation/widgets/sacred_share_card.dart';
import 'package:bhaktivaani/features/reader/presentation/widgets/stanza_share_bottom_sheet.dart';
import 'package:bhaktivaani/features/reader/presentation/bloc/reader_event.dart';

void main() {
  group('SacredShareCard Widget Tests', () {
    testWidgets('renders Gujarati work title, stanza counter, and sacred text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SacredShareCard(
                workTitleGu: 'શિવ તાંડવ સ્તોત્રમ્',
                workTitleEn: 'Shiv Tandav Stotram',
                stanzaLabel: 'શ્લોક ૧',
                stanzaOrder: 1,
                totalStanzas: 15,
                textPrimary: 'જટાટવીગલજ્જલ પ્રવાહપાવિતસ્થલે...',
                textSecondary: 'Jatatavi galajjala pravaha...',
                workSlug: 'shiv-tandav-stotram',
                format: ShareCardFormat.story,
                theme: ShareCardTheme.kesari,
                scriptMode: ScriptMode.dual,
              ),
            ),
          ),
        ),
      );

      // Verify invocation and title
      expect(find.text('॥ श्री गणेशाय नमः ॥'), findsOneWidget);
      expect(find.text('શિવ તાંડવ સ્તોત્રમ્'), findsOneWidget);
      expect(find.text('Shiv Tandav Stotram'), findsOneWidget);

      // Verify stanza badge
      expect(find.text('શ્લોક ૧  •  1 / 15'), findsOneWidget);

      // Verify sacred primary text
      expect(find.text('જટાટવીગલજ્જલ પ્રવાહપાવિતસ્થલે...'), findsOneWidget);

      // Verify secondary IAST phonetics in dual mode
      expect(find.text('Jatatavi galajjala pravaha...'), findsOneWidget);

      // Verify subtle, non-intrusive watermark signature
      expect(find.text('~ 🪔 ~'), findsOneWidget);
      expect(find.text('અન્વય • anvay.app/r/shiv-tandav-stotram/1'), findsOneWidget);
    });

    testWidgets('renders in Post (1:1) format correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SacredShareCard(
                workTitleGu: 'ૐ જય શિવ ઓમકારા',
                workTitleEn: 'Om Jai Shiv Omkara',
                stanzaLabel: 'આરતી કડી ૧',
                stanzaOrder: 1,
                totalStanzas: 8,
                textPrimary: 'એકાનન ચતુરાનન પંચાનન રાજે...',
                workSlug: 'om-jai-shiv-omkara',
                format: ShareCardFormat.post,
                theme: ShareCardTheme.mandir,
              ),
            ),
          ),
        ),
      );

      expect(find.text('ૐ જય શિવ ઓમકારા'), findsOneWidget);
      expect(find.text('આરતી કડી ૧  •  1 / 8'), findsOneWidget);
      expect(find.text('અન્વય • anvay.app/r/om-jai-shiv-omkara/1'), findsOneWidget);
    });

    testWidgets('renders Pavitra (Ivory) theme without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SacredShareCard(
                workTitleGu: 'શ્રી હનુમાન ચાલીસા',
                workTitleEn: 'Shri Hanuman Chalisa',
                stanzaLabel: 'દોહા ૧',
                stanzaOrder: 1,
                totalStanzas: 43,
                textPrimary: 'શ્રીગુરુ ચરન સરોજ રજ...',
                workSlug: 'hanuman-chalisa',
                format: ShareCardFormat.story,
                theme: ShareCardTheme.pavitra,
              ),
            ),
          ),
        ),
      );

      expect(find.text('શ્રી હનુમાન ચાલીસા'), findsOneWidget);
      expect(find.text('દોહા ૧  •  1 / 43'), findsOneWidget);
    });
  });

  group('StanzaShareBottomSheet Widget Tests', () {
    testWidgets('opens modal and displays format chips, themes, and social buttons', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    StanzaShareBottomSheet.show(
                      context,
                      workTitleGu: 'શિવ તાંડવ સ્તોત્રમ્',
                      workTitleEn: 'Shiv Tandav Stotram',
                      stanzaLabel: 'શ્લોક ૧',
                      stanzaOrder: 1,
                      totalStanzas: 15,
                      textPrimary: 'જટાટવીગલજ્જલ પ્રવાહપાવિતસ્થલે...',
                      workSlug: 'shiv-tandav-stotram',
                    );
                  },
                  child: const Text('Open Share'),
                );
              },
            ),
          ),
        ),
      );

      // Tap button to open share bottom sheet
      await tester.tap(find.text('Open Share'));
      await tester.pumpAndSettle();

      // Verify Modal Title
      expect(find.text('Share શ્લોક ૧'), findsOneWidget);

      // Verify Format options
      expect(find.text('Story (9:16)'), findsOneWidget);
      expect(find.text('Post (1:1)'), findsOneWidget);

      // Verify Social Share Buttons
      expect(find.text('Instagram Stories'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('More Options'), findsOneWidget);
      expect(find.text('Copy Link'), findsOneWidget);

      // Verify Theme options
      expect(find.text('Kesari'), findsOneWidget);
      expect(find.text('Mandir'), findsOneWidget);
      expect(find.text('Pavitra'), findsOneWidget);

      // Tap Post (1:1) format chip
      await tester.tap(find.text('Post (1:1)'));
      await tester.pumpAndSettle();

      // Tap Mandir theme
      await tester.tap(find.text('Mandir'));
      await tester.pumpAndSettle();

      // Verify live preview is still present
      expect(find.text('Share શ્લોક ૧'), findsOneWidget);
    });
  });
}
