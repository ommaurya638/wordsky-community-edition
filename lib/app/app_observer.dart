import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/app_logger.dart';

class AppRiverpodObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    AppLogger.info(
      'Provider ${provider.name ?? provider.runtimeType} updated: $newValue',
      'RiverpodObserver',
    );
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    AppLogger.error(
      'Provider ${provider.name ?? provider.runtimeType} failed',
      error,
      stackTrace,
      'RiverpodObserver',
    );
  }
}
