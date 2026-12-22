import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared single-step Android Back and in-app Back handler.
///
/// - When the navigation stack has a previous route, pops exactly one step.
/// - When opened as the root of the router stack (e.g. via `context.go` or
///   a redirect), intercepts Back and navigates to [fallbackRoute] instead of
///   closing the application.
/// - Guards against rapid duplicate Back presses or pops while a route
///   transition is already underway.
class SafeBackScope extends StatelessWidget {
  const SafeBackScope({
    super.key,
    required this.fallbackRoute,
    required this.child,
  });

  final String fallbackRoute;
  final Widget child;

  static bool _handlingBack = false;

  static bool canPopSafely(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null) return router.canPop();
    return Navigator.of(context).canPop();
  }

  static void goBack(BuildContext context, {required String fallbackRoute}) {
    if (_handlingBack || !context.mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return;

    _handlingBack = true;
    try {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(fallbackRoute);
        }
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handlingBack = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = canPopSafely(context);
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        goBack(context, fallbackRoute: fallbackRoute);
      },
      child: child,
    );
  }
}
