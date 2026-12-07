import 'package:depd_mvvm_2025/data/app_exception.dart';
import 'package:depd_mvvm_2025/data/network/base_api_service.dart';
import 'package:depd_mvvm_2025/data/network/network_api_service.dart';
import 'package:depd_mvvm_2025/model/model.dart';

/// Repository untuk menangani logika bisnis endpoint Direct Search Method
/// (Search Domestic Destination, Search International Destination, Calculate International Cost).
class InternationalRepository {
  final BaseApiServices _apiServices;

  InternationalRepository({BaseApiServices? apiServices})
    : _apiServices = apiServices ?? NetworkApiServices();

  /// Mencari lokasi asal/tujuan domestik secara langsung (Direct Search Method).
  Future<List<DomesticDestination>> searchDomesticDestination(
    String query, {
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _apiServices.getApiResponse(
        'destination/domestic-destination',
        queryParameters: {'search': query, 'limit': limit, 'offset': offset},
      );

      final meta = response['meta'];
      if (meta == null || meta['status'] != 'success') {
        throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
      }

      final data = response['data'];
      if (data is! List) return [];

      return data
          .whereType<Map<String, dynamic>>()
          .map(DomesticDestination.fromJson)
          .toList();
    } on NotFoundException {
      // RajaOngkir mengembalikan 404 saat keyword pencarian tidak cocok dengan data manapun
      return [];
    }
  }

  /// Mencari negara tujuan internasional berdasarkan nama negara (Direct Search Method).
  Future<List<InternationalDestination>> searchInternationalDestination(
    String query, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await _apiServices.getApiResponse(
        'destination/international-destination',
        queryParameters: {'search': query, 'limit': limit, 'offset': offset},
      );

      final meta = response['meta'];
      if (meta == null || meta['status'] != 'success') {
        throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
      }

      final data = response['data'];
      if (data is! List) return [];

      return data
          .whereType<Map<String, dynamic>>()
          .map(InternationalDestination.fromJson)
          .toList();
    } on NotFoundException {
      return [];
    }
  }

  /// Menghitung estimasi biaya pengiriman internasional (`calculate/international-cost`).
  Future<List<InternationalCost>> checkInternationalCost({
    required String origin,
    required String destination,
    required int weight,
    required String courier,
    String? price,
  }) async {
    try {
      final payload = <String, String>{
        'origin': origin,
        'destination': destination,
        'weight': weight.toString(),
        'courier': courier,
        if (price != null && price.isNotEmpty) 'price': price,
      };

      final response = await _apiServices.postApiResponse(
        'calculate/international-cost',
        payload,
      );

      final meta = response['meta'];
      if (meta == null || meta['status'] != 'success') {
        throw Exception("API Error: ${meta?['message'] ?? 'Unknown error'}");
      }

      final data = response['data'];
      if (data is! List) return [];

      return data
          .whereType<Map<String, dynamic>>()
          .map(InternationalCost.fromJson)
          .toList();
    } on NotFoundException {
      return [];
    }
  }
}
