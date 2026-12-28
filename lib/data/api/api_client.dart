import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/core/failures.dart';
import 'package:health_fitness_tracker/core/strings.dart';
import 'package:health_fitness_tracker/data/auth/auth_repository.dart';
import 'package:health_fitness_tracker/domain/api_models.dart';

/// HTTP client for the in-house API (PRD-01 §4).
///
/// - base URL from `--dart-define=API_BASE_URL`
/// - a fresh Firebase ID token per call; on 401 refresh once and retry
/// - first call waits up to 30 s (free-host cold start), later calls 10 s
/// - one retry on timeout / connection error / 5xx for idempotent calls
/// - every error becomes a typed [ApiFailure]
class ApiClient {
  ApiClient({required this.baseUrl, required AuthRepository auth, Dio? dio})
    : _auth = auth,
      _dio = dio ?? Dio();

  final String baseUrl;
  final AuthRepository _auth;
  final Dio _dio;
  bool _warm = false;

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<Map<String, Object?>> get(
    String path, {
    Map<String, Object?>? query,
  }) => _send('GET', path, query: query);

  Future<Map<String, Object?>> post(String path, [Object? body]) =>
      _send('POST', path, body: body ?? const <String, Object?>{});

  Future<Map<String, Object?>> put(String path, Object? body) =>
      _send('PUT', path, body: body);

  Future<Map<String, Object?>> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    bool idempotent = true,
  }) async {
    if (!isConfigured) {
      throw const ApiFailure(
        ApiCodes.notConfigured,
        Strings.errApiNotConfigured,
      );
    }
    var refreshed = false;
    var retried = false;
    while (true) {
      final timeout = _warm
          ? AppConstants.apiTimeout
          : AppConstants.apiColdStartTimeout;
      try {
        final token = await _auth.freshIdToken(forceRefresh: refreshed);
        final res = await _dio.request<Object?>(
          '$baseUrl$path',
          data: body,
          queryParameters: query,
          options: Options(
            method: method,
            connectTimeout: timeout,
            sendTimeout: timeout,
            receiveTimeout: timeout,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          ),
        );
        _warm = true;
        final data = res.data;
        return data is Map ? data.cast<String, Object?>() : const {};
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (e.response != null) _warm = true;
        if (status == 401 && !refreshed) {
          refreshed = true;
          continue;
        }
        final transient =
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.connectionError ||
            (status != null && status >= 500 && status != 503);
        if (transient && idempotent && !retried) {
          retried = true;
          continue;
        }
        throw _mapDio(e);
      } on AppFailure {
        rethrow;
      }
    }
  }

  static ApiFailure _mapDio(DioException e) {
    if (e.response != null) {
      return apiFailureFrom(e.response!.statusCode, e.response!.data);
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => const ApiFailure(
        ApiCodes.timeout,
        Strings.errApiTimeout,
      ),
      _ => const ApiFailure(ApiCodes.network, Strings.errNoNetwork),
    };
  }
}

/// Typed endpoints (PRD-03 §4).
class VitalApi {
  VitalApi(this._client);

  final ApiClient _client;

  bool get isConfigured => _client.isConfigured;

  Future<Targets> computeTargets(Map<String, Object?> inputs) async =>
      Targets.fromApi(await _client.post('/api/targets', inputs));

  Future<GeoLocation> setLocation(String city) async =>
      GeoLocation.fromApi(await _client.put('/api/location', {'city': city}));

  Future<WeatherInfo> weatherToday() async =>
      WeatherInfo.fromApi(await _client.get('/api/weather/today'));

  Future<DailyScore?> dailyScore({String? date}) async => DailyScore.fromApi(
    await _client.get(
      '/api/score/daily',
      query: date == null ? null : {'date': date},
    ),
  );

  Future<DailyScore?> recompute(String date) async => DailyScore.fromApi(
    await _client.post('/api/daily/recompute', {'date': date}),
  );

  Future<BurnEstimate> burn({
    required String activity,
    required int durationMin,
    double? weightKg,
  }) async => BurnEstimate.fromApi(
    await _client.post('/api/workout/burn', {
      'activity': activity,
      'durationMin': durationMin,
      'weightKg': ?weightKg,
    }),
  );

  Future<WeeklyReport?> weeklyInsights(String week) async =>
      WeeklyReport.fromApi(
        await _client.get('/api/insights/weekly', query: {'week': week}),
        week: week,
      );

  Future<GoalSuggestion?> suggestGoals(String week) async =>
      GoalSuggestion.fromApi(
        await _client.post('/api/goals/suggest', {'week': week}),
      );
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: AppConstants.apiBaseUrl,
    auth: ref.watch(authRepositoryProvider),
  ),
);

final vitalApiProvider = Provider<VitalApi>(
  (ref) => VitalApi(ref.watch(apiClientProvider)),
);
