import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kroy_bikroy/core/config/api_endpoints.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multivendor_ecom/core/config/api_endpoints.dart';
import 'package:multivendor_ecom/core/domain/errors/failure.dart';
import 'package:multivendor_ecom/core/domain/result.dart';
import 'package:multivendor_ecom/core/network/dio_client.dart';
import 'package:multivendor_ecom/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:multivendor_ecom/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:multivendor_ecom/features/auth/data/models/auth_session_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/auth_tokens_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/requests/forgot_password_request_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/requests/login_request_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/requests/refresh_token_request_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/requests/register_request_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/requests/reset_password_request_model.dart';
import 'package:multivendor_ecom/features/auth/data/models/user_model.dart';
import 'package:multivendor_ecom/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/auth_session.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/auth_tokens.dart';
import 'package:multivendor_ecom/features/auth/domain/entities/user_entity.dart';

import 'auth_test_helpers.dart';

class _MockDioClient extends Mock implements DioClient {}

Response<Map<String, dynamic>> _okResponse(
  String path,
  Map<String, dynamic> body, {
  int statusCode = 200,
}) {
  return Response<Map<String, dynamic>>(
    requestOptions: RequestOptions(path: path),
    statusCode: statusCode,
    data: body,
  );
}

DioException _badResponse(
  String path, {
  required int statusCode,
  required String message,
  String? errorCode,
  List<Map<String, dynamic>>? errorMessages,
}) {
  return DioException(
    requestOptions: RequestOptions(path: path),
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: path),
      statusCode: statusCode,
      data: {
        'success': false,
        'message': message,
        'errorCode': errorCode,
        'errorMessages':
            errorMessages ??
            [
              {'path': '', 'message': message},
            ],
        'errorSources': [
          {'type': 'ApiError', 'details': message},
        ],
      },
    ),
  );
}

void main() {
  group('Auth request & response model serialization', () {
    test('request models serialize expected Postman JSON keys', () {
      expect(
        const LoginRequestModel(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        ).toJson(),
        {'email': 'carol@marketplace.demo', 'password': 'Demo@12345'},
      );

      expect(
        const RegisterRequestModel(
          name: 'Student One',
          email: 'student@example.com',
          password: 'Example123',
        ).toJson(),
        {
          'name': 'Student One',
          'email': 'student@example.com',
          'password': 'Example123',
          'role': 'user',
        },
      );

      expect(
        const RegisterRequestModel(
          name: 'Store Owner',
          email: 'owner@example.com',
          password: 'Example123',
          role: 'admin',
          adminKey: 'test-admin-key',
        ).toJson(),
        {
          'name': 'Store Owner',
          'email': 'owner@example.com',
          'password': 'Example123',
          'role': 'admin',
          'adminKey': 'test-admin-key',
        },
      );

      expect(
        const ForgotPasswordRequestModel(email: 'no-account@example.com')
            .toJson(),
        {'email': 'no-account@example.com'},
      );

      expect(const RefreshTokenRequestModel(refreshToken: 'ref-123').toJson(), {
        'refreshToken': 'ref-123',
      });

      expect(
        const ResetPasswordRequestModel(
          token: 'tok-123',
          newPassword: 'NewSecret123',
        ).toJson(),
        {'token': 'tok-123', 'newPassword': 'NewSecret123'},
      );
    });

    test(
      'UserModel parses id/_id, roles, createdAt, and UserEntity initial',
      () {
        final user = UserModel.fromJson({
          '_id': 'mongo-id-1',
          'name': '  alice',
          'email': 'alice@example.com',
          'role': 'admin',
          'createdAt': '2026-11-05T09:21:14.657Z',
        });

        expect(user.id, 'mongo-id-1');
        expect(user.role, UserRole.seller);
        expect(user.toJson()['role'], 'admin');

        final entity = user.toEntity();
        expect(entity.isSeller, isTrue);
        expect(entity.hasValidRole, isTrue);
        expect(entity.initial, 'A');
        expect(UserModel.fromEntity(entity).toJson()['id'], 'mongo-id-1');

        expect(UserRole.fromString('user'), UserRole.buyer);
        expect(UserRole.fromString('admin'), UserRole.seller);
        expect(UserRole.fromString(null), UserRole.unknown);
        expect(UserRole.fromString(''), UserRole.unknown);
        expect(UserRole.fromString('moderator'), UserRole.unknown);
      },
    );

    test('AuthSessionModel & AuthTokensModel deserialize and throw on malformed payload', () {
      final envelope = sampleLoginEnvelope(role: 'user');
      final session = AuthSessionModel.fromJson(
        envelope['data'] as Map<String, dynamic>,
      );

      expect(session.user.email, 'carol@marketplace.demo');
      expect(session.accessToken, 'access-jwt-123');
      expect(session.refreshToken, 'refresh-jwt-123');
      expect(session.toEntity().tokens.accessToken, 'access-jwt-123');
      expect(session.toJson()['accessToken'], 'access-jwt-123');

      final tokens = AuthTokensModel.fromJson({
        'accessToken': 'new-access',
        'refreshToken': 'new-refresh',
      });
      expect(tokens.toEntity().refreshToken, 'new-refresh');
      expect(tokens.toJson(), {
        'accessToken': 'new-access',
        'refreshToken': 'new-refresh',
      });

      expect(
        () => AuthSessionModel.fromJson({'accessToken': 'missing-user'}),
        throwsFormatException,
      );
      expect(
        () => AuthSessionModel.fromJson({
          'user': sampleUserJson(role: 'user'),
          'accessToken': '',
        }),
        throwsFormatException,
      );
    });
  });

  group('AuthRemoteDataSourceImpl & AuthRepositoryImpl (API scenarios)', () {
    late _MockDioClient dioClient;
    late TestInMemoryTokenStorage tokenStorage;
    late AuthRepositoryImpl repository;

    setUp(() {
      dioClient = _MockDioClient();
      tokenStorage = TestInMemoryTokenStorage();
      repository = AuthRepositoryImpl(
        remoteDataSource: AuthRemoteDataSourceImpl(dioClient),
        localDataSource: AuthLocalDataSourceImpl(tokenStorage),
      );
    });

    test(
      'login 200 OK persists tokens + role and returns AuthSession',
      () async {
        when(
          () => dioClient.post(
            ApiEndpoints.authLogin,
            data: {'email': 'carol@marketplace.demo', 'password': 'Demo@12345'},
          ),
        ).thenAnswer(
          (_) async => _okResponse(
            ApiEndpoints.authLogin,
            sampleLoginEnvelope(role: 'admin'),
          ),
        );

        final result = await repository.login(
          email: 'carol@marketplace.demo',
          password: 'Demo@12345',
        );

        expect(result, isA<Success<AuthSession>>());
        final session = result.dataOrNull!;
        expect(session.user.role, UserRole.seller);
        expect(tokenStorage.cachedAccessToken, 'access-jwt-123');
        expect(tokenStorage.cachedRefreshToken, 'refresh-jwt-123');
        expect(tokenStorage.cachedUserRole, 'admin');
      },
    );

    test(
      'login rejects missing or unknown role without persisting tokens',
      () async {
        when(
          () =>
              dioClient.post(ApiEndpoints.authLogin, data: any(named: 'data')),
        ).thenAnswer(
          (_) async => _okResponse(
            ApiEndpoints.authLogin,
            sampleLoginEnvelope(role: 'superadmin'),
          ),
        );

        final unknownResult = await repository.login(
          email: 'weird@marketplace.demo',
          password: 'Demo@12345',
        );

        expect(unknownResult.failureOrNull, isA<ForbiddenFailure>());
        expect(tokenStorage.cachedAccessToken, isNull);
        expect(tokenStorage.cachedUserRole, isNull);

        when(
          () =>
              dioClient.post(ApiEndpoints.authLogin, data: any(named: 'data')),
        ).thenAnswer(
          (_) async => _okResponse(ApiEndpoints.authLogin, {
            'success': true,
            'statusCode': 200,
            'message': 'Logged in',
            'data': {
              'user': {
                'id': 'u1',
                'name': 'Missing Role',
                'email': 'm@example.com',
                'createdAt': '2026-11-05T09:21:14.657Z',
              },
              'accessToken': 'jwt-123',
              'refreshToken': 'ref-123',
            },
          }),
        );

        final missingResult = await repository.login(
          email: 'm@example.com',
          password: 'Demo@12345',
        );
        expect(missingResult.failureOrNull, isA<ForbiddenFailure>());
        expect(tokenStorage.cachedAccessToken, isNull);
      },
    );

    test(
      'login 401 returns UnauthorizedFailure without persisting tokens',
      () async {
        when(
          () =>
              dioClient.post(ApiEndpoints.authLogin, data: any(named: 'data')),
        ).thenThrow(
          _badResponse(
            ApiEndpoints.authLogin,
            statusCode: 401,
            message: 'Invalid email or password',
            errorCode: 'UNAUTHORIZED',
          ),
        );

        final result = await repository.login(
          email: 'wrong@example.com',
          password: 'bad',
        );

        expect(result.failureOrNull, isA<UnauthorizedFailure>());
        expect(result.failureOrNull?.message, 'Invalid email or password');
        expect(tokenStorage.cachedAccessToken, isNull);
      },
    );

    test(
      'register 201 saves tokens and maps 400 validation field errors',
      () async {
        when(
          () => dioClient.post(
            ApiEndpoints.authRegister,
            data: {
              'name': 'Student One',
              'email': 'student@example.com',
              'password': 'Example123',
              'role': 'user',
            },
          ),
        ).thenAnswer(
          (_) async => _okResponse(
            ApiEndpoints.authRegister,
            sampleLoginEnvelope(role: 'user'),
            statusCode: 201,
          ),
        );

        final okResult = await repository.register(
          name: 'Student One',
          email: 'student@example.com',
          password: 'Example123',
        );
        expect(okResult.isSuccess, isTrue);
        expect(tokenStorage.cachedUserRole, 'user');

        when(
          () => dioClient.post(
            ApiEndpoints.authRegister,
            data: any(named: 'data'),
          ),
        ).thenThrow(
          _badResponse(
            ApiEndpoints.authRegister,
            statusCode: 400,
            message: 'Email already exists',
            errorMessages: [
              {'path': 'email', 'message': 'Email already exists'},
            ],
          ),
        );

        final errResult = await repository.register(
          name: 'Student One',
          email: 'dup@example.com',
          password: 'Example123',
        );
        final failure = errResult.failureOrNull as ValidationFailure;
        expect(failure.fieldErrors['email'], 'Email already exists');
      },
    );

    test(
      'register seller (admin + adminKey) 201 saves admin role and 403 fails',
      () async {
        when(
          () => dioClient.post(
            ApiEndpoints.authRegister,
            data: {
              'name': 'Store Owner',
              'email': 'owner@example.com',
              'password': 'Example123',
              'role': 'admin',
              'adminKey': 'valid-test-key',
            },
          ),
        ).thenAnswer(
          (_) async => _okResponse(
            ApiEndpoints.authRegister,
            sampleLoginEnvelope(role: 'admin'),
            statusCode: 201,
          ),
        );

        final sellerResult = await repository.register(
          name: 'Store Owner',
          email: 'owner@example.com',
          password: 'Example123',
          role: UserRole.seller,
          adminKey: 'valid-test-key',
        );
        expect(sellerResult.isSuccess, isTrue);
        expect(sellerResult.dataOrNull?.user.role, UserRole.seller);
        expect(tokenStorage.cachedUserRole, 'admin');

        when(
          () => dioClient.post(
            ApiEndpoints.authRegister,
            data: any(named: 'data'),
          ),
        ).thenThrow(
          _badResponse(
            ApiEndpoints.authRegister,
            statusCode: 403,
            message: 'Invalid admin registration key',
          ),
        );

        final forbiddenResult = await repository.register(
          name: 'Store Owner',
          email: 'owner@example.com',
          password: 'Example123',
          role: UserRole.seller,
          adminKey: 'wrong-key',
        );
        expect(forbiddenResult.failureOrNull, isA<ForbiddenFailure>());
      },
    );

    test('forgotPassword 200 OK & resetPassword 400 failure', () async {
      when(
        () => dioClient.post(
          ApiEndpoints.authForgotPassword,
          data: {'email': 'carol@marketplace.demo'},
        ),
      ).thenAnswer(
        (_) async => _okResponse(ApiEndpoints.authForgotPassword, {
          'success': true,
          'statusCode': 200,
          'message': 'Reset email sent',
        }),
      );

      final okResult = await repository.forgotPassword(
        email: 'carol@marketplace.demo',
      );
      expect(okResult.isSuccess, isTrue);

      when(
        () => dioClient.post(
          ApiEndpoints.authResetPassword,
          data: any(named: 'data'),
        ),
      ).thenThrow(
        _badResponse(
          ApiEndpoints.authResetPassword,
          statusCode: 400,
          message: 'Invalid or expired reset token',
        ),
      );

      final resetErr = await repository.resetPassword(
        token: 'bad-token',
        newPassword: 'Password123',
      );
      expect(resetErr.failureOrNull, isA<ValidationFailure>());
    });

    test('refreshToken rotates tokens while keeping stored role', () async {
      await tokenStorage.saveTokens(
        accessToken: 'old-a',
        refreshToken: 'old-r',
        userRole: 'admin',
      );

      when(
        () => dioClient.post(
          ApiEndpoints.authRefreshToken,
          data: {'refreshToken': 'old-r'},
        ),
      ).thenAnswer(
        (_) async => _okResponse(ApiEndpoints.authRefreshToken, {
          'success': true,
          'statusCode': 200,
          'message': 'Tokens refreshed',
          'data': {'accessToken': 'new-a', 'refreshToken': 'new-r'},
        }),
      );

      final result = await repository.refreshToken(refreshToken: 'old-r');
      expect(result, isA<Success<AuthTokens>>());
      expect(tokenStorage.cachedAccessToken, 'new-a');
      expect(tokenStorage.cachedRefreshToken, 'new-r');
      expect(tokenStorage.cachedUserRole, 'admin');
    });

    test(
      'getCurrentUser updates role on 200 and clears session on 401',
      () async {
        await tokenStorage.saveTokens(
          accessToken: 'token',
          refreshToken: 'refresh',
          userRole: 'user',
        );

        when(() => dioClient.get(ApiEndpoints.authMe)).thenAnswer(
          (_) async => _okResponse(ApiEndpoints.authMe, {
            'success': true,
            'statusCode': 200,
            'message': 'Current user',
            'data': sampleUserJson(role: 'admin'),
          }),
        );

        final ok = await repository.getCurrentUser();
        expect(ok.dataOrNull?.role, UserRole.seller);
        expect(tokenStorage.cachedUserRole, 'admin');

        when(() => dioClient.get(ApiEndpoints.authMe)).thenAnswer(
          (_) async => _okResponse(ApiEndpoints.authMe, {
            'success': true,
            'statusCode': 200,
            'message': 'Current user',
            'data': sampleUserJson(role: 'unknown-role'),
          }),
        );

        final invalidRole = await repository.getCurrentUser();
        expect(invalidRole.failureOrNull, isA<ForbiddenFailure>());
        expect(tokenStorage.cachedAccessToken, isNull);

        when(() => dioClient.get(ApiEndpoints.authMe)).thenThrow(
          _badResponse(
            ApiEndpoints.authMe,
            statusCode: 401,
            message: 'Invalid or expired token',
            errorCode: 'INVALID_TOKEN',
          ),
        );

        final expired = await repository.getCurrentUser();
        expect(expired.failureOrNull, isA<UnauthorizedFailure>());
        expect(tokenStorage.cachedAccessToken, isNull);
        expect(tokenStorage.clearCalls, 2);
      },
    );

    test('logout clears local tokens on success and even when server returns 401 or error', () async {
      await tokenStorage.saveTokens(
        accessToken: 'a',
        refreshToken: 'r',
        userRole: 'user',
      );
      when(() => dioClient.post(ApiEndpoints.authLogout)).thenAnswer(
        (_) async => _okResponse(ApiEndpoints.authLogout, {
          'success': true,
          'statusCode': 200,
          'message': 'Logged out',
        }),
      );

      final ok = await repository.logout();
      expect(ok.isSuccess, isTrue);
      expect(tokenStorage.cachedAccessToken, isNull);

      await tokenStorage.saveTokens(
        accessToken: 'a2',
        refreshToken: 'r2',
        userRole: 'user',
      );
      when(() => dioClient.post(ApiEndpoints.authLogout)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.authLogout),
          type: DioExceptionType.connectionError,
        ),
      );

      final netErr = await repository.logout();
      expect(netErr.failureOrNull, isA<NetworkFailure>());
      expect(tokenStorage.cachedAccessToken, isNull);
    });
  });
}
