import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  static const String connectionMessage =
      "Can't connect. Check that the server is running.";
  static const String unavailableMessage =
      'Outfit service is unavailable. Try again.';
  static const String rejectedFileMessage = 'Please choose a clear photo.';
  static const String genericMessage = 'Something went wrong. Try again.';

  @override
  String toString() => message;
}

class ApiClient {
  const ApiClient();

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    return Uri.parse('${AppConfig.apiUrl}$path')
        .replace(queryParameters: queryParameters);
  }

  Map<String, String> get _jsonHeaders => const {
        'Content-Type': 'application/json',
      };

  Future<http.Response> _guard(
    Future<http.Response> Function() action, {
    Duration timeout = AppConfig.defaultTimeout,
  }) async {
    try {
      return await action().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiException.connectionMessage);
    } on SocketException {
      throw const ApiException(ApiException.connectionMessage);
    } on http.ClientException {
      throw const ApiException(ApiException.connectionMessage);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Map<String, dynamic> _decodeJson(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw const ApiException(ApiException.genericMessage);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  ApiException _statusError(http.Response response, {bool isUpload = false}) {
    if (response.statusCode == 503) {
      return const ApiException(ApiException.unavailableMessage);
    }
    if (isUpload &&
        (response.statusCode == 400 ||
            response.statusCode == 415 ||
            response.statusCode == 422)) {
      return const ApiException(ApiException.rejectedFileMessage);
    }
    return const ApiException(ApiException.genericMessage);
  }

  Future<List<Item>> listItems() async {
    final response = await _guard(
      () => http.get(_uri('/users/${AppConfig.userId}/items')),
    );
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
    final data = _decodeJson(response);
    try {
      final rawItems = data['items'] as List<dynamic>;
      return rawItems
          .map((item) => Item.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Future<Item> uploadItem(String filePath) async {
    final response = await _guard(
      () async {
        final request = http.MultipartRequest(
          'POST',
          _uri('/users/${AppConfig.userId}/items'),
        );
        request.files.add(await http.MultipartFile.fromPath('file', filePath));
        final streamed = await request.send();
        return http.Response.fromStream(streamed);
      },
      timeout: AppConfig.longTimeout,
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw _statusError(response, isUpload: true);
    }
    final data = _decodeJson(response);
    try {
      return Item.fromJson(data);
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Future<Item> updateCategory(String itemId, String category) async {
    final response = await _guard(
      () => http.put(
        _uri('/users/${AppConfig.userId}/items/$itemId/category'),
        headers: _jsonHeaders,
        body: jsonEncode({'category': category}),
      ),
    );
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
    final data = _decodeJson(response);
    try {
      return Item.fromJson(data);
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Future<void> deleteItem(String itemId) async {
    final response = await _guard(
      () => http.delete(_uri('/users/${AppConfig.userId}/items/$itemId')),
    );
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
  }

  Future<List<Outfit>> suggestOutfits({int topK = 3}) async {
    final response = await _guard(
      () => http.get(
        _uri('/users/${AppConfig.userId}/outfits', {'top_k': '$topK'}),
      ),
      timeout: AppConfig.longTimeout,
    );
    if (response.statusCode == 404) {
      return const [];
    }
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
    final data = _decodeJson(response);
    try {
      final rawOutfits = data['outfits'] as List<dynamic>;
      return rawOutfits
          .map((o) => Outfit.fromSuggestedJson(o as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Future<void> saveOutfit(Outfit outfit) async {
    final response = await _guard(
      () => http.post(
        _uri('/users/${AppConfig.userId}/outfits/saved'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'item_ids': outfit.itemIds,
          'score': outfit.score,
        }),
      ),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw _statusError(response);
    }
  }

  Future<List<Outfit>> listSavedOutfits() async {
    final response = await _guard(
      () => http.get(_uri('/users/${AppConfig.userId}/outfits/saved')),
    );
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
    final data = _decodeJson(response);
    try {
      final rawOutfits = data['saved_outfits'] as List<dynamic>;
      return rawOutfits
          .map((o) => Outfit.fromSavedJson(o as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const ApiException(ApiException.genericMessage);
    }
  }

  Future<void> deleteSavedOutfit(String outfitId) async {
    final response = await _guard(
      () => http.delete(
        _uri('/users/${AppConfig.userId}/outfits/saved/$outfitId'),
      ),
    );
    if (response.statusCode != 200) {
      throw _statusError(response);
    }
  }
}
