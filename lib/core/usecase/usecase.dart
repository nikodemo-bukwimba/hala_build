// lib/core/usecase/usecase.dart

import 'package:dartz/dartz.dart';
import '../error/failures.dart';

/// Base contract for all use cases that take [Params] and return [Type].
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Sentinel for use cases that take no parameters.
class NoParams {}