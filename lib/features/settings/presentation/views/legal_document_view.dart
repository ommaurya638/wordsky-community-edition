import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/wr_theme.dart';
import '../../../../routes/route_paths.dart';
import '../../../../routes/safe_back_scope.dart';

class LegalDocumentView extends StatefulWidget {
  const LegalDocumentView({
    super.key,
    required this.title,
    required this.document,
    this.showNotices = false,
  });

  final String title;
  final String document;
  final bool showNotices;

  @override
  State<LegalDocumentView> createState() => _LegalDocumentViewState();
}

class _LegalDocumentViewState extends State<LegalDocumentView> {
  static const _channel = MethodChannel('wordsky_community_edition/links');
  static const _localRoutes = <String, String>{};
  static final _link = RegExp(r'^\[([^\]]+)\]\(((?:https://|mailto:)[^)]+)\)$');
  static final _paragraph = RegExp(r'\r?\n\s*\r?\n');
  static const _reading = TextStyle(
    color: WRTheme.navy,
    fontSize: 15,
    height: 1.54,
    fontWeight: FontWeight.w500,
  );
  late final _text = rootBundle.loadString('docs/${widget.document}.md');
  late final _nunito = rootBundle.loadString('assets/fonts/OFL-Nunito.txt');
  late final _music = rootBundle.loadString('docs/WORD_SKY_RUSH_MUSIC.txt');

  Future<void> _open(String link) async {
    final route = _localRoutes[link];
    final router = GoRouter.maybeOf(context);
    if (route != null && router != null) {
      router.push(route);
      return;
    }

    var opened = false;
    try {
      opened = await _channel.invokeMethod<bool>('open', link) ?? false;
    } on PlatformException {
      // Clipboard fallback for devices without a handler.
    } on MissingPluginException {
      // Clipboard fallback for non-Android platforms.
    }
    if (opened || !mounted) return;
    final uri = Uri.parse(link);
    final email = uri.scheme == 'mailto';
    await Clipboard.setData(ClipboardData(text: email ? uri.path : link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(email ? 'Email address copied.' : 'Link copied.')),
    );
  }

  @override
  Widget build(BuildContext context) => SafeBackScope(
    fallbackRoute: RoutePaths.home,
    child: Scaffold(
      backgroundColor: WRTheme.skyBottom,
      appBar: AppBar(
        backgroundColor: WRTheme.skyBottom,
        foregroundColor: WRTheme.navy,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        title: Text(
          'WordSky Community Edition',
          style: WRTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        titleSpacing: 12,
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<String>(
          future: _text,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'This document could not be opened.',
                  style: _reading,
                ),
              );
            }
            final markdown = snapshot.data;
            if (markdown == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final blocks = markdown
                .trim()
                .split(_paragraph)
                .where((block) => !block.startsWith('# '));
            return SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                widget.title,
                                style: WRTheme.titleLarge.copyWith(
                                  fontSize: 27,
                                  height: 1.16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: Color(0xFFE0D9CC)),
                            const SizedBox(height: 14),
                            if (widget.showNotices)
                              ..._licenseSections(blocks)
                            else
                              for (final block in blocks) _block(block),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _block(String block) {
    if (block.startsWith('## ')) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 7),
        child: Semantics(
          header: true,
          child: Text(block.substring(3), style: WRTheme.titleMedium),
        ),
      );
    }
    final link = _link.firstMatch(block);
    if (link != null) {
      final label = link[1]!;
      final target = link[2]!;
      final action = label == 'Contact Support' || target.startsWith('mailto:');
      return _action(label, () => _open(target), primary: action);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(block, style: _reading),
    );
  }

  List<Widget> _licenseSections(Iterable<String> blocks) {
    final sections = <String, List<String>>{};
    List<String>? content;
    for (final block in blocks) {
      if (block.startsWith('## ')) {
        content = sections.putIfAbsent(block.substring(3), () => []);
      } else {
        content?.add(block);
      }
    }
    return [
      for (final entry in sections.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Material(
            color: const Color(0xFFFFFCF5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E2DA)),
            ),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(entry.key, style: WRTheme.titleMedium),
              shape: const Border(),
              collapsedShape: const Border(),
              iconColor: WRTheme.navy,
              collapsedIconColor: WRTheme.navySoft,
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              childrenPadding: const EdgeInsets.fromLTRB(16, 3, 16, 14),
              children: [
                for (final block in entry.value) _block(block),
                if (entry.key == 'Fonts') _fullNotice(_nunito),
                if (entry.key == 'Music') _fullNotice(_music),
                if (entry.key == 'Software packages')
                  _action(
                    'Flutter and package licenses',
                    () => showLicensePage(
                      context: context,
                      applicationName: 'WordSky Community Edition',
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _fullNotice(Future<String> notice) => FutureBuilder<String>(
    future: notice,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return const Text('This notice could not be opened.', style: _reading);
      }
      return Text(snapshot.data ?? '', style: _reading);
    },
  );

  Widget _action(
    String label,
    VoidCallback onPressed, {
    bool primary = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: primary
          ? FilledButton.icon(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: WRTheme.skyBlueLip,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 48),
                alignment: AlignmentDirectional.centerStart,
              ),
              icon: const Icon(Icons.mail_outline_rounded, size: 19),
              label: Text(label),
            )
          : TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: WRTheme.skyBlueLip,
                minimumSize: const Size(0, 48),
                alignment: AlignmentDirectional.centerStart,
              ),
              child: Text(label),
            ),
    ),
  );
}
