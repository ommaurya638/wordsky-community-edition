import 'package:flutter/widgets.dart';

import 'legal_document_view.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) => const LegalDocumentView(
    title: 'Privacy Policy',
    document: 'PRIVACY_POLICY',
  );
}
