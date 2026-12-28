import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:zemyora/config/app_config.dart';
import 'package:zemyora/features/login/view/login_screen.dart';
import 'package:zemyora/helpers/sp_helper.dart';
import 'package:zemyora/helpers/url_helpers.dart';
import 'package:zemyora/models/app_error_model.dart';
import 'package:zemyora/providers/_mixins.dart';
import 'package:zemyora/utils/extensions.dart';
import 'package:zemyora/utils/interceptors.dart';
import 'package:zemyora/utils/sp_keys.dart' as sp_keys;
import 'package:zemyora/utils/urls.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '_mixins_api.dart';

class WebAPIService with WebAPIMixin, MixinAPIProvider {
  static final WebAPIService _instance = WebAPIService._initialise();

  WebAPIService._initialise()
    : _dio = Dio(
        BaseOptions(
          baseUrl: UrlHelpers.baseURL,
          // connectTimeout: 5000, receiveTimeout: 3000,
          headers: {"accept": "application/json"},
        ),
      ) {
    _dio.interceptors.add(_AuthTokenInterceptor(_dio));
    if (kDebugMode) {
      dio.interceptors.add(_ApiDeveloperLogInterceptor());
      dio.interceptors.add(AppStackInterceptorBuilder.appStackInterceptor);
    }
  }

  factory WebAPIService() => _instance;

  final Dio _dio;

  Dio get dio => _dio;

  Future<bool> initTokenToHeader({bool initToken = true}) =>
      getTokenFromSharedPref().then((token) {
        if (token?.isEmpty ?? true) {
          return true;
        }
        if (_dio.options.headers.containsKey('Authorization')) {
          _dio.options.headers.remove('Authorization');
        }
        if (initToken) {
          _dio.options.headers.putIfAbsent(
            'Authorization',
            () => 'Bearer $token',
          );
          debugPrint('Authorization==>${token!}');
        }
        return true;
      });

  ///initialize language code in header
  Future<bool> initLangPrefToHeader() =>
      getLanguageSharedPref().then((languageCode) async {
        if (_dio.options.headers.containsKey('lang')) {
          _dio.options.headers.remove('lang');
        }
        _dio.options.headers.putIfAbsent('lang', () => languageCode ?? 'en');
        return true;
      });

  /// Initializes the tenant code in the header.
  ///
  /// This function retrieves the tenant code from shared preferences and sets it
  /// in the Dio headers. If the 'tenant' header already exists, it is removed
  /// before setting the new tenant code.
  ///
  /// Returns a [Future] that completes with `true` when the tenant code is successfully set.
  Future<bool> initTenantPrefToHeader() =>
      getTenantCodeSharedPref().then((tenantCode) async {
        if (_dio.options.headers.containsKey('tenant')) {
          _dio.options.headers.remove('tenant');
        }
        _dio.options.headers.putIfAbsent('tenant', () => tenantCode ?? '0');
        return true;
      });

  /// Executes an API call and handles its response.
  ///
  /// This function performs the following steps:
  /// 1. Calls the provided API method.
  /// 2. Validates the response status and data.
  /// 3. Converts the response data using the provided converter function.
  /// 4. Calls the [onSuccess] callback if the response is successful.
  /// 5. Handles any errors using the [onDioError] function and calls the [onError] callback if provided.
  ///
  /// The function also supports refreshing the API call using the [functionToRefresh] parameter.
  ///
  /// - [methodToCall]: The API method to call, which returns a [Future] of [Response].
  /// - [converter]: A function to convert the response data.
  /// - [onError]: An optional callback for handling errors.
  /// - [onSuccess]: An optional callback for handling successful responses.
  /// - [functionToRefresh]: An optional function to refresh the API call.
  ///
  /// Returns a [Future] that completes with the converted response data.
  Future<T> executeAPI<T>({
    required Future<Response<dynamic>> methodToCall,
    required FutureOr<T> Function(Map<dynamic, dynamic> value) converter,
    Function(AppError msg)? onError,
    Function(T value)? onSuccess,
    Function? functionToRefresh,
  }) {
    return methodToCall
        .then(validateResStatusData)
        .then(converter)
        .then((value) {
          onSuccess?.call(value);
          return value;
        })
        .catchError((ex) {
          onDioError(
            ex,
            'setRegistrationVerifyOTP',
            apiFunction: functionToRefresh,
          );
          throw ex;
        }, test: (ex) => ex is DioException)
        .handleAPIException(
          handleAPIException: handleAPIException,
          onShowError: (msg) {
            onError?.call(msg);
          },
        );
  }
}

class _AuthTokenInterceptor extends Interceptor {
  final Dio _dio;
  Future<String?>? _refreshInFlight;

  _AuthTokenInterceptor(this._dio);

  bool _isPublicAuthPath(String path) {
    return path.contains('/auth/otp/') ||
        path.contains('/auth/complete-profile/') ||
        path.contains('/auth/token/refresh/') ||
        path.contains('/auth/login/') ||
        path.contains('/auth/register/') ||
        path.contains('/api/v1/doctors/') ||
        path.contains('/api/v1/clinics/');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers.putIfAbsent('Accept-Language', () => 'en');
    if (_isPublicAuthPath(options.path)) {
      options.headers.remove('Authorization');
      handler.next(options);
      return;
    }

    final token = await SpHelper.getString(sp_keys.keyToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (status == 401 &&
        !alreadyRetried &&
        !_isPublicAuthPath(err.requestOptions.path)) {
      final newToken = await _refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        try {
          final opts = err.requestOptions;
          opts.headers['Authorization'] = 'Bearer $newToken';
          opts.extra['_retried'] = true;
          final retryResponse = await _dio.fetch<dynamic>(opts);
          handler.resolve(retryResponse);
          return;
        } catch (_) {
          // Fall through to original error if retry also fails.
        }
      } else {
        await _handleSessionExpired();
      }
    }

    handler.next(err);
  }

  Future<String?> _refreshAccessToken() {
    _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    return _refreshInFlight!;
  }

  Future<String?> _performRefresh() async {
    try {
      final refreshToken = await SpHelper.getString(sp_keys.keyRefreshToken);
      if (refreshToken == null || refreshToken.isEmpty) {
        return null;
      }

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: UrlHelpers.baseURL,
          headers: const {
            'accept': 'application/json',
            'Accept-Language': 'en',
          },
        ),
      );
      if (kDebugMode) {
        refreshDio.interceptors.add(_ApiDeveloperLogInterceptor());
      }

      final res = await refreshDio.post<dynamic>(
        urlAuthTokenRefresh,
        data: {'refresh': refreshToken},
      );

      if (res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        final newAccess = (data['access'] ?? data['access_token'])?.toString();
        final newRefresh =
            (data['refresh'] ?? data['refresh_token'])?.toString();
        if (newAccess != null && newAccess.isNotEmpty) {
          await SpHelper.saveString(sp_keys.keyToken, newAccess);
          _dio.options.headers['Authorization'] = 'Bearer $newAccess';
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await SpHelper.saveString(sp_keys.keyRefreshToken, newRefresh);
          }
          return newAccess;
        }
      }
    } catch (e) {
      debugPrint('Token refresh failed: $e');
    }
    return null;
  }

  Future<void> _handleSessionExpired() async {
    await SpHelper.saveString(sp_keys.keyToken, '');
    await SpHelper.saveString(sp_keys.keyRefreshToken, '');
    _dio.options.headers.remove('Authorization');
    AppConfig.navKey.currentState?.pushNamedAndRemoveUntil(
      LoginScreen.routeName,
      (route) => false,
    );
  }
}

class _ApiDeveloperLogInterceptor extends Interceptor {
  static const _encoder = JsonEncoder.withIndent('  ');

  String _formatBody(dynamic data) {
    if (data == null) return 'null';
    if (data is FormData) {
      return 'FormData(fields: ${data.fields}, files: ${data.files.map((e) => e.key).toList()})';
    }
    try {
      return _encoder.convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '┌── API REQUEST ──────────────────────────────────────\n'
      '│ ${options.method} ${options.uri}\n'
      '│ Headers: ${_formatBody(options.headers)}\n'
      '│ Query: ${_formatBody(options.queryParameters)}\n'
      '│ Body: ${_formatBody(options.data)}\n'
      '└─────────────────────────────────────────────────────',
      name: 'API',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      '┌── API RESPONSE ─────────────────────────────────────\n'
      '│ ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}\n'
      '│ Body: ${_formatBody(response.data)}\n'
      '└─────────────────────────────────────────────────────',
      name: 'API',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '┌── API ERROR ────────────────────────────────────────\n'
      '│ ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} ${err.requestOptions.uri}\n'
      '│ Message: ${err.message}\n'
      '│ Body: ${_formatBody(err.response?.data)}\n'
      '└─────────────────────────────────────────────────────',
      name: 'API',
      error: err,
    );
    handler.next(err);
  }
}
