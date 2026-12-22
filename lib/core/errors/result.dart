import 'app_failure.dart';

/// A type-safe Result monad representing either Success [T] or Failure [E].
sealed class Result<T, E extends AppFailure> {
  const Result();

  /// Create a successful result.
  const factory Result.success(T data) = Success<T, E>;

  /// Create a failure result.
  const factory Result.failure(E failure) = FailureResult<T, E>;

  bool get isSuccess => this is Success<T, E>;
  bool get isFailure => this is FailureResult<T, E>;

  T? get dataOrNull => switch (this) {
    Success(data: final d) => d,
    FailureResult() => null,
  };

  E? get failureOrNull => switch (this) {
    Success() => null,
    FailureResult(failure: final f) => f,
  };

  R when<R>({
    required R Function(T data) success,
    required R Function(E failure) failure,
  }) {
    return switch (this) {
      Success(data: final d) => success(d),
      FailureResult(failure: final f) => failure(f),
    };
  }

  Result<R, E> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success(data: final d) => Result.success(transform(d)),
      FailureResult(failure: final f) => Result.failure(f),
    };
  }
}

final class Success<T, E extends AppFailure> extends Result<T, E> {
  final T data;
  const Success(this.data);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Success<T, E> && other.data == data);

  @override
  int get hashCode => data.hashCode;

  @override
  String toString() => 'Result.success($data)';
}

final class FailureResult<T, E extends AppFailure> extends Result<T, E> {
  final E failure;
  const FailureResult(this.failure);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FailureResult<T, E> && other.failure == failure);

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Result.failure($failure)';
}
