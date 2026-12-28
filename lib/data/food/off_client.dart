import 'package:dio/dio.dart';

import 'package:health_fitness_tracker/core/constants.dart';
import 'package:health_fitness_tracker/data/food/off_normaliser.dart';
import 'package:health_fitness_tracker/domain/food_item.dart';

/// Open Food Facts is down, slow or rate-limiting us.
class OffUnavailable implements Exception {
  const OffUnavailable(this.reason);
  final String reason;
}

/// Direct device → Open Food Facts search (P2). Its own [Dio] with the
/// mandatory custom User-Agent; read-only; never called per keystroke
/// (the caller enforces submit-only and the throttle).
///
/// Endpoint order (D9): Search-a-licious first, legacy `/cgi/search.pl` when
/// it fails. One retry with a 1 s back-off on 5xx only (PRD-02 §2.4).
class OffClient {
  OffClient({Dio? dio, Duration retryDelay = const Duration(seconds: 1)})
    : _dio = dio ?? Dio(),
      _retryDelay = retryDelay;

  final Dio _dio;
  final Duration _retryDelay;

  static const _fields =
      'code,product_name,product_name_en,brands,nutriments,serving_quantity';

  Options get _options => Options(
    headers: {'User-Agent': AppConstants.offUserAgent},
    connectTimeout: AppConstants.foodTimeout,
    receiveTimeout: AppConstants.foodTimeout,
    responseType: ResponseType.json,
  );

  Future<List<FoodItem>> search(String query) async {
    try {
      final body = await _get('https://search.openfoodfacts.org/search', {
        'q': query,
        'page_size': AppConstants.maxFoodItems,
        'fields': _fields,
      });
      final hits = body['hits'];
      if (hits is List) return OffNormaliser.normalise(hits);
    } on OffUnavailable catch (e) {
      // 429 means "slow down": do not hit the legacy endpoint as well.
      if (e.reason == '429') rethrow;
    }
    final legacy = await _get('https://world.openfoodfacts.org/cgi/search.pl', {
      'search_terms': query,
      'search_simple': 1,
      'action': 'process',
      'json': 1,
      'page_size': AppConstants.maxFoodItems,
      'fields': _fields,
    });
    final products = legacy['products'];
    if (products is List) return OffNormaliser.normalise(products);
    throw const OffUnavailable('shape');
  }

  Future<Map<String, Object?>> _get(
    String url,
    Map<String, Object?> query, {
    bool retried = false,
  }) async {
    try {
      final res = await _dio.get<Object?>(
        url,
        queryParameters: query,
        options: _options,
      );
      final data = res.data;
      if (data is Map) return data.cast<String, Object?>();
      throw const OffUnavailable('shape');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 429) throw const OffUnavailable('429');
      if (status != null && status >= 500 && !retried) {
        await Future<void>.delayed(_retryDelay);
        return _get(url, query, retried: true);
      }
      throw OffUnavailable(status?.toString() ?? e.type.name);
    }
  }
}
