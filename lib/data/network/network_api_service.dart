import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:depd_mvvm_2025/data/app_exception.dart';
import 'package:depd_mvvm_2025/data/network/base_api_service.dart';
import 'package:depd_mvvm_2025/shared/shared.dart';

/// Implementasi BaseApiServices untuk menangani request GET, POST ke API RajaOngkir.
class NetworkApiServices implements BaseApiServices {
  /// Melakukan request GET ke endpoint dengan dukungan query parameters opsional.
  /// Mengembalikan JSON ter-decode atau melempar exception yang sesuai.
  @override
  Future<dynamic> getApiResponse(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final cleanParams = queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      );
      final uri = Uri.https(
        Const.baseUrl,
        Const.subUrl + endpoint,
        cleanParams != null && cleanParams.isNotEmpty ? cleanParams : null,
      );

      // Log request GET (untuk debug: URL + header).
      _logRequest('GET', uri, Const.apiKey);

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'key': Const.apiKey,
            },
          )
          .timeout(const Duration(seconds: 20));

      // Penanganan respons (status + decode JSON + pemetaan error).
      return _returnResponse(response);
    } on SocketException {
      // Tidak ada koneksi jaringan.
      throw NoInternetException('Tidak ada koneksi internet.');
    } on TimeoutException {
      // Waktu request melewati batas timeout.
      throw FetchDataException('Network request timeout!');
    } on BadRequestException {
      rethrow;
    } on NotFoundException {
      rethrow;
    } on ServerErrorException {
      rethrow;
    } on FetchDataException {
      rethrow;
    } catch (e) {
      // Error tak terduga saat runtime.
      throw FetchDataException('Unexpected error: $e');
    }
  }

  /// Melakukan request POST dengan body form-url-encoded.
  /// Mengembalikan JSON ter-decode atau melempar AppException yang sesuai.
  @override
  Future<dynamic> postApiResponse(String endpoint, dynamic data) async {
    try {
      final uri = Uri.https(Const.baseUrl, Const.subUrl + endpoint);

      // Log request POST termasuk payload body.
      _logRequest('POST', uri, Const.apiKey, data);

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              'key': Const.apiKey,
            },
            body: data,
          )
          .timeout(const Duration(seconds: 20));

      // Delegasi parsing respons dan pemetaan error.
      return _returnResponse(response);
    } on SocketException {
      // Perangkat offline.
      throw NoInternetException('No internet connection!');
    } on TimeoutException {
      // Jaringan lambat atau server tidak merespon.
      throw FetchDataException('Network request timeout!');
    } on FormatException {
      // Format respons tidak valid saat decode.
      throw FetchDataException('Invalid response format!');
    } on BadRequestException {
      rethrow;
    } on NotFoundException {
      rethrow;
    } on ServerErrorException {
      rethrow;
    } on FetchDataException {
      rethrow;
    } catch (e) {
      // Fallback umum.
      throw FetchDataException('Unexpected error: $e');
    }
  }

  /// Print debug metadata request (method, URL, header, body).
  void _logRequest(String method, Uri uri, String apiKey, [dynamic data]) {
    print("== $method REQUEST ==");
    // print("API Key: { key: $apiKey }");
    print("Final URL ($method): $uri");
    if (data != null) {
      print("Data body: $data");
    }
    print("");
  }

  /// Print debug detail respons (status, content-type, body).
  void _logResponse(int statusCode, String? contentType, String body) {
    print("Status code: $statusCode");
    print("Content-Type: ${contentType ?? '-'}");

    if (body.isEmpty) {
      print("Body: <empty>");
    } else {
      String formattedBody;
      try {
        final decoded = jsonDecode(body);
        const encoder = JsonEncoder.withIndent('  ');
        formattedBody = encoder.convert(decoded);
      } catch (_) {
        formattedBody = body;
      }

      const maxLen = 8000;
      if (formattedBody.length > maxLen) {
        print(
          "Body (terpotong): ${formattedBody.substring(0, maxLen)}... [${formattedBody.length - maxLen} lebih karakter]",
        );
      } else {
        print("Body: $formattedBody");
      }
    }
    print("");
  }

  /// Mengekstrak pesan error dari body JSON RajaOngkir jika tersedia.
  String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final meta = decoded['meta'];
        if (meta is Map<String, dynamic> && meta['message'] != null) {
          return meta['message'].toString();
        }
        if (decoded['message'] != null) {
          return decoded['message'].toString();
        }
      }
    } catch (_) {}
    return body;
  }

  /// Memetakan HTTP response menjadi JSON ter-decode atau melempar exception bertipe.
  dynamic _returnResponse(http.Response response) {
    _logResponse(
      response.statusCode,
      response.headers['content-type'],
      response.body,
    );

    switch (response.statusCode) {
      case 200:
        try {
          final decoded = jsonDecode(response.body);
          // decoded null (tidak terjadi di Dart, tapi tetap dicek).
          if (decoded == null) throw FetchDataException('Empty JSON');
          return decoded;
        } catch (_) {
          // JSON tidak bisa di-decode pada status sukses.
          throw FetchDataException('Invalid JSON');
        }

      case 400:
        // Error dari sisi client: payload/parameter salah.
        throw BadRequestException(_extractErrorMessage(response.body));

      case 404:
        // Resource atau endpoint tidak ditemukan.
        throw NotFoundException(_extractErrorMessage(response.body));

      case 500:
        // Kegagalan dari sisi server.
        throw ServerErrorException(_extractErrorMessage(response.body));

      default:
        // Status lain yang tidak ditangani.
        throw FetchDataException(
          'Unexpected status ${response.statusCode}: ${_extractErrorMessage(response.body)}',
        );
    }
  }
}
