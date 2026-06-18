import 'package:dio/dio.dart';
import 'failures.dart';

Future<Either<Failure, T>> guard<T>(Future<T> Function() fetch) async {
  try {
    final result = await fetch();
    return Right(result);
  } on DioException catch (e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return Left(NetworkFailure('Không thể kết nối đến máy chủ'));
      case DioExceptionType.badResponse:
        return Left(ServerFailure(
            'Lỗi máy chủ: ${e.response?.statusCode ?? "unknown"}'));
      default:
        return Left(ServerFailure('Đã xảy ra lỗi: ${e.message}'));
    }
  } on FormatException {
    return Left(InvalidSourceFailure('Dữ liệu không đúng định dạng'));
  } catch (e) {
    return Left(ServerFailure('Đã xảy ra lỗi: $e'));
  }
}
