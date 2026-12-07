import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:a2_prova_de_indice_djeffer/models/city_data.dart';
import 'package:http/http.dart' as http;

enum ApiFailure { offline, timeout, httpError, invalidData }

class ApiResult {
  final CityData? data;
  final ApiFailure? failure;
  final int? statusCode;

  const ApiResult.success(this.data) : failure = null, statusCode = 200;

  const ApiResult.failure(this.failure, [this.statusCode]) : data = null;

  bool get ok => data != null;
}

class ApiService {
  final String baseUrl;
  final String endpoint;
  final Duration timeout;

  const ApiService({
    required this.baseUrl,
    required this.endpoint,
    required this.timeout,
  });

  String get url => '$baseUrl$endpoint';

  Future<ApiResult> fetch() async {
    final client = http.Client();
    try {
      final response = await client
          .get(Uri.parse(url), headers: {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) {
        return ApiResult.failure(ApiFailure.httpError, response.statusCode);
      }
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        return ApiResult.success(CityData.fromJson(decoded));
      } catch (_) {
        return const ApiResult.failure(ApiFailure.invalidData);
      }
    } on TimeoutException {
      return const ApiResult.failure(ApiFailure.timeout);
    } on SocketException {
      return const ApiResult.failure(ApiFailure.offline);
    } on http.ClientException {
      return const ApiResult.failure(ApiFailure.offline);
    } on HandshakeException {
      return const ApiResult.failure(ApiFailure.offline);
    } catch (_) {
      return const ApiResult.failure(ApiFailure.offline);
    } finally {
      client.close();
    }
  }
}
