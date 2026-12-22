import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/core/errors/app_failure.dart';
import 'package:wordsky_community_edition/core/errors/result.dart';

void main() {
  group('Result Monad Tests', () {
    test('Success result returns data and matches when', () {
      const result = Result<int, AppFailure>.success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, equals(42));
      expect(result.failureOrNull, isNull);

      final mapped = result.map((data) => data * 2);
      expect(mapped.dataOrNull, equals(84));

      final value = result.when(
        success: (data) => 'Value: $data',
        failure: (f) => 'Error: ${f.message}',
      );
      expect(value, equals('Value: 42'));
    });

    test('Failure result returns failure and matches when', () {
      const failure = NetworkFailure(message: 'No connection');
      const result = Result<int, AppFailure>.failure(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, equals(failure));

      final mapped = result.map((data) => data * 2);
      expect(mapped.isFailure, isTrue);

      final value = result.when(
        success: (data) => 'Value: $data',
        failure: (f) => 'Error: ${f.message}',
      );
      expect(value, equals('Error: No connection'));
    });
  });
}
