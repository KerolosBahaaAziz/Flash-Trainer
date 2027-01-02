import 'package:dio/dio.dart';

import '../../../../data/network/api_endpoints.dart';
import '../../../../data/network/api_exception.dart';
import '../../../../data/network/dio_client.dart';
import '../../../../data/providers/session_storage.dart';
import '../models/onboarding_request.dart';
import '../models/update_profile_request.dart';
import '../models/user_account_response.dart';

/// The Users API (backend: src/modules/users/users.controller.ts). Every call
/// is for the signed-in member, so each sends the saved access token. When it
/// has expired, the app's session interceptor renews it and repeats the call.
class UserRemoteDataSource {
  UserRemoteDataSource({required this.client, required this.session});

  final DioClient client;
  final SessionStorage session;

  Future<UserAccountResponse> getMe() =>
      _send(() async => client.dio.get<Map<String, dynamic>>(
            ApiEndpoints.usersMe,
            options: await _auth(),
          ));

  Future<UserAccountResponse> completeOnboarding(OnboardingRequest request) =>
      _send(() async => client.dio.post<Map<String, dynamic>>(
            ApiEndpoints.usersMeOnboarding,
            data: request.toJson(),
            options: await _auth(),
          ));

  Future<UserAccountResponse> updateProfile(UpdateProfileRequest request) =>
      _send(() async => client.dio.patch<Map<String, dynamic>>(
            ApiEndpoints.usersMeProfile,
            data: request.toJson(),
            options: await _auth(),
          ));

  Future<Options> _auth() async {
    final token = await session.readAccessToken();
    return Options(headers: {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    });
  }

  Future<UserAccountResponse> _send(
      Future<Response<Map<String, dynamic>>> Function() request) async {
    try {
      final response = await request();
      final body = response.data;
      if (body == null || body['success'] != true) {
        throw ApiException.fromJson(
          body ?? <String, dynamic>{},
          fallbackStatusCode: response.statusCode,
        );
      }
      return UserAccountResponse.fromJson(body);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
