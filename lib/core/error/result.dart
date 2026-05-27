import 'failure.dart';

/// Lightweight `Either`-style result used as the return type of usecases and
/// repositories, avoiding a heavyweight functional dependency.
///
/// Pattern-match with Dart 3 switch expressions:
/// ```dart
/// switch (result) {
///   Ok(:final value) => ...,
///   Err(:final failure) => ...,
/// }
/// ```
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  /// The value when [Ok], otherwise null.
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) =>
      switch (this) {
        Ok<T>(:final value) => onOk(value),
        Err<T>(:final failure) => onErr(failure),
      };
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
