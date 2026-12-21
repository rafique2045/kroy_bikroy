import 'package:dio/dio.dart';

import '../../../../core/config/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/exceptions/api_exception.dart';
import '../../../../core/network/models/api_response_model.dart';
import '../models/auth_session_model.dart';
import '../models/auth_tokens_model.dart';
import '../models/requests/change_password_request_model.dart';
import '../models/requests/forgot_password_request_model.dart';
import '../models/requests/login_request_model.dart';
import '../models/requests/refresh_token_request_model.dart';
import '../models/requests/register_request_model.dart';
import '../models/requests/reset_password_request_model.dart';
import '../models/requests/update_profile_request_model.dart';
import '../models/user_model.dart';

/// Contract for remote authentication API calls via [DioClient].
abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> login(LoginRequestModel request);
  Future<AuthSessionModel> register(RegisterRequestModel request);
  Future<void> forgotPassword(ForgotPasswordRequestModel request);
  Future<void> resetPassword(ResetPasswordRequestModel request);
  Future<AuthTokensModel> refreshToken(RefreshTokenRequestModel request);
  Future<UserModel> getCurrentUser();
  Future<UserModel> updateProfileName(UpdateProfileRequestModel request);
  Future<AuthTokensModel> changePassword(ChangePasswordRequestModel request);
  Future<void> logout();
}

/// Dio-backed implementation of [AuthRemoteDataSource].
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<AuthSessionModel> login(LoginRequestModel request) async {
    final response = await _client.post(
      ApiEndpoints.authLogin,
      data: request.toJson(),
    );
    return _unwrapRequiredData(
      response,
      (raw) => AuthSessionModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<AuthSessionModel> register(RegisterRequestModel request) async {
    final response = await _client.post(
      ApiEndpoints.authRegister,
      data: request.toJson(),
    );
    return _unwrapRequiredData(
      response,
      (raw) => AuthSessionModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel request) async {
    final response = await _client.post(
      ApiEndpoints.authForgotPassword,
      data: request.toJson(),
    );
    _assertEnvelopeSuccess(response);
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel request) async {
    final response = await _client.post(
      ApiEndpoints.authResetPassword,
      data: request.toJson(),
    );
    _assertEnvelopeSuccess(response);
  }

  @override
  Future<AuthTokensModel> refreshToken(RefreshTokenRequestModel request) async {
    final response = await _client.post(
      ApiEndpoints.authRefreshToken,
      data: request.toJson(),
    );
    return _unwrapRequiredData(
      response,
      (raw) => AuthTokensModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await _client.get(ApiEndpoints.authMe);
    return _unwrapRequiredData(
      response,
      (raw) => UserModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<UserModel> updateProfileName(UpdateProfileRequestModel request) async {
    final response = await _client.patch(
      ApiEndpoints.authMe,
      data: request.toJson(),
    );
    return _unwrapRequiredData(
      response,
      (raw) => UserModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<AuthTokensModel> changePassword(
    ChangePasswordRequestModel request,
  ) async {
    final response = await _client.patch(
      ApiEndpoints.authChangePassword,
      data: request.toJson(),
    );
    return _unwrapRequiredData(
      response,
      (raw) => AuthTokensModel.fromJson(_requireMap(raw)),
    );
  }

  @override
  Future<void> logout() async {
    final response = await _client.post(ApiEndpoints.authLogout);
    _assertEnvelopeSuccess(response);
  }

  ApiResponseModel<T> _assertEnvelopeSuccess<T>(
    Response<Map<String, dynamic>> response, [
    T Function(Object? rawData)? parser,
  ]) {
    final body = response.data;
    if (body == null) {
      throw ApiException(
        message: 'Empty response from server.',
        statusCode: response.statusCode,
      );
    }

    final parsed = ApiResponseModel<T>.fromJson(body, parser);
    if (!parsed.success) {
      throw ApiException(
        message: parsed.message.isNotEmpty ? parsed.message : 'Request failed.',
        statusCode: parsed.statusCode ?? response.statusCode,
      );
    }
    return parsed;
  }

  T _unwrapRequiredData<T>(
    Response<Map<String, dynamic>> response,
    T Function(Object? rawData) parser,
  ) {
    final envelope = _assertEnvelopeSuccess<T>(response, parser);
    final data = envelope.data;
    if (data == null) {
      throw ApiException(
        message: 'Missing response payload.',
        statusCode: envelope.statusCode ?? response.statusCode,
      );
    }
    return data;
  }

  Map<String, dynamic> _requireMap(Object? raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    throw const ApiException(message: 'Unexpected response format.');
  }
}
