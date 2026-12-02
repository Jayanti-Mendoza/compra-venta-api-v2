import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../utils/env.dart';
import 'token_service.dart';

class HttpService extends GetxService {
  final TokenService _tokenService = Get.find<TokenService>();

  Map<String, String> get _headers {
    final token = _tokenService.getToken();

    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final url = '${Env.apiBaseUrl}$endpoint';

    if (queryParams == null || queryParams.isEmpty) {
      return Uri.parse(url);
    }

    return Uri.parse(url).replace(
      queryParameters: queryParams.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  Future<dynamic> get(String endpoint, {Map<String, dynamic>? query}) async {
    final response = await http.get(
      _buildUri(endpoint, query),
      headers: _headers,
    );

    return _handleResponse(response);
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) async {
    final response = await http.post(
      _buildUri(endpoint),
      headers: _headers,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) async {
    final response = await http.put(
      _buildUri(endpoint),
      headers: _headers,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(_buildUri(endpoint), headers: _headers);

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;

    dynamic body;

    try {
      body = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (_) {
      body = null;
    }

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    }

    final message = body is Map && body['message'] != null
        ? body['message'].toString()
        : 'Ocurrió un error inesperado';

    throw Exception(message);
  }
}
