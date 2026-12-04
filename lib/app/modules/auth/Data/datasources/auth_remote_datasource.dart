import 'package:dio/dio.dart';

import '../../../../data/network/api_endpoints.dart';
import '../../../../data/network/api_exception.dart';
import '../../../../data/network/dio_client.dart';
import '../models/logout_request.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({required this.client});

  final DioClient client;

  Future<void> logout(LogoutRequest request) async {
    try {
      await client.dio.post<void>(
        ApiEndpoints.logout,
        data: request.toJson(),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
