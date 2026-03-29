// lib/core/errors/app_errors.dart

abstract class AppFailure {
  final String message;
  final String? code;
  const AppFailure(this.message, {this.code});

  @override
  String toString() => 'AppFailure[$code]: $message';
}

class AuthFailure extends AppFailure {
  const AuthFailure(super.message, {super.code});
}

class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, {super.code});
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message, {super.code});
}

class FirestoreFailure extends AppFailure {
  const FirestoreFailure(super.message, {super.code});
}

class GpsFailure extends AppFailure {
  const GpsFailure(super.message, {super.code});
}

class ImageFailure extends AppFailure {
  const ImageFailure(super.message, {super.code});
}

class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure(super.message, {super.code});
}

// Result type - evita excepcions no controlades
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}

class Failure<T> extends Result<T> {
  final AppFailure failure;
  const Failure(this.failure);
}

extension ResultX<T> on Result<T> {
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T get value => (this as Success<T>).value;
  AppFailure get failure => (this as Failure<T>).failure;

  R when<R>({
    required R Function(T value) success,
    required R Function(AppFailure failure) failure,
  }) {
    return switch (this) {
      Success<T> s => success(s.value),
      Failure<T> f => failure(f.failure),
    };
  }
}
