import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
class Failure with _$Failure {
  const factory Failure.serverError([String? message]) = _ServerError;
  const factory Failure.cacheError([String? message]) = _CacheError;
  const factory Failure.networkError([String? message]) = _NetworkError;
  const factory Failure.unauthorized([String? message]) = _Unauthorized;
  const factory Failure.permissionDenied([String? message]) = _PermissionDenied;
  const factory Failure.unexpected([String? message]) = _Unexpected;
}