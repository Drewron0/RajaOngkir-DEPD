/// Kelas abstrak sebagai kontrak layer jaringan yang kemudian diimplementasi oleh kelas turunan.
abstract class BaseApiServices {
  /// Melakukan request GET ke endpoint (dengan query parameters opsional)
  /// dan mengembalikan respon dinamis.
  Future<dynamic> getApiResponse(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  });

  /// Melakukan request POST ke URL dengan payload data dan mengembalikan respon dinamis.
  Future<dynamic> postApiResponse(String url, dynamic data);
}
