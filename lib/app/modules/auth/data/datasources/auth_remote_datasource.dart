import 'package:dio/dio.dart';

import '../../../../data/models/base_response.dart';
import '../../../../data/network/api_endpoints.dart';
import '../../../../data/network/api_exception.dart';
import '../../../../data/network/dio_client.dart';
import '../../domain/entities/change_password_params.dart';
import '../../domain/entities/login_params.dart';
import '../../domain/entities/register_params.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/logout_request.dart';
import '../models/register_request.dart';
import '../models/register_response.dart';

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

  Future<RegisterResponse> register(RegisterParams params) async {
    try {
      final request = RegisterRequest.fromParams(params);
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: request.toJson(),
      );

      final body = response.data;

      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }

      return RegisterResponse.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<LoginResponse> login(LoginParams params) async {
    try {
      final request = LoginRequest(
        identifier: params.identifier,
        password: params.password,
        deviceName: params.deviceName,
        deviceOs: params.deviceOs,
      );
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: request.toJson(),
      );

      final body = response.data;

      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }

      return LoginResponse.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BaseResponse> forgetPassword(String email) async {
    try {
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.forgetPassword,
        data: {'email': email},
      );

      final body = response.data;

      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }

      return BaseResponse.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BaseResponse> changePassword(
    ChangePasswordParams params, {
    String? accessToken,
  }) async {
    try {
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.changePassword,
        data: params.toJson(),
        options: accessToken != null && accessToken.isNotEmpty
            ? Options(headers: {'Authorization': 'Bearer $accessToken'})
            : null,
      );

      final body = response.data;

      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }

      return BaseResponse.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BaseResponse> deleteAccount(
    String password, {
    required String accessToken,
  }) async {
    try {
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.deleteAccount,
        data: {'password': password},
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      final body = response.data;

      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }

      return BaseResponse.fromJson(body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Resends a verification email for the currently registered/signed-in user.
  /// The access token is passed explicitly so this works immediately after
  /// registration, even if the auth interceptor has not re-read secure storage.
  Future<void> sendEmailVerification({required String accessToken}) async {
    try {
      final response = await client.dio.post<Map<String, dynamic>>(
        ApiEndpoints.emailVerification,
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );

      final body = response.data;
      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
