import 'package:flutter/widgets.dart';

import 'legal_document_view.dart';

class TermsOfUseView extends StatelessWidget {
  const TermsOfUseView({super.key});

  @override
  Widget build(BuildContext context) =>
      const LegalDocumentView(title: 'Terms of Use', document: 'TERMS_OF_USE');
}
