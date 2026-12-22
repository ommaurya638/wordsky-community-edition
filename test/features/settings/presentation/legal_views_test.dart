import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/features/settings/presentation/views/legal_document_view.dart';

void main() {
  testWidgets('Privacy Notice renders offline-only disclosures', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentView(
          title: 'Privacy Notice',
          document: 'PRIVACY_POLICY',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacy Notice'), findsOneWidget);
    expect(find.textContaining('fully offline'), findsOneWidget);
    expect(find.textContaining('@gmail.com'), findsNothing);
    expect(find.textContaining('.web.app'), findsNothing);
  });

  testWidgets('Terms of Use renders community edition notice', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentView(
          title: 'Terms of Use',
          document: 'TERMS_OF_USE',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Terms of Use'), findsOneWidget);
    expect(find.textContaining('5-level Word Rain'), findsOneWidget);
  });

  testWidgets('Open Source Licenses renders font and music notices', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LegalDocumentView(
          title: 'Open Source Licenses',
          document: 'THIRD_PARTY_LICENSES',
          showNotices: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open Source Licenses'), findsOneWidget);
    expect(find.textContaining('Nunito'), findsWidgets);
    expect(find.textContaining('Sky Garden'), findsWidgets);
  });
}
