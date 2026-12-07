import 'package:flutter/material.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/repository/international_repository.dart';

/// ViewModel untuk mengelola state pencarian asal domestik, tujuan negara internasional,
/// serta perhitungan ongkos kirim internasional (Direct Search Method).
class InternationalViewModel with ChangeNotifier {
  final InternationalRepository _repo;

  InternationalViewModel({InternationalRepository? repository})
    : _repo = repository ?? InternationalRepository();

  // State hasil pencarian origin domestik
  ApiResponse<List<DomesticDestination>> domesticOriginList =
      ApiResponse.notStarted();
  DomesticDestination? selectedOrigin;

  // State hasil pencarian negara tujuan internasional
  ApiResponse<List<InternationalDestination>> internationalDestinationList =
      ApiResponse.notStarted();
  InternationalDestination? selectedDestination;

  // State hasil kalkulasi ongkir internasional
  ApiResponse<List<InternationalCost>> internationalCostList =
      ApiResponse.notStarted();

  bool isLoading = false;

  void _setDomesticOriginList(ApiResponse<List<DomesticDestination>> response) {
    domesticOriginList = response;
    notifyListeners();
  }

  void _setInternationalDestinationList(
    ApiResponse<List<InternationalDestination>> response,
  ) {
    internationalDestinationList = response;
    notifyListeners();
  }

  void _setInternationalCostList(
    ApiResponse<List<InternationalCost>> response,
  ) {
    internationalCostList = response;
    notifyListeners();
  }

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void selectOrigin(DomesticDestination? origin) {
    selectedOrigin = origin;
    notifyListeners();
  }

  void selectDestination(InternationalDestination? destination) {
    selectedDestination = destination;
    notifyListeners();
  }

  /// Cari lokasi asal di Indonesia menggunakan Direct Search (`destination/domestic-destination`).
  Future<void> searchDomesticOrigins(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _setDomesticOriginList(ApiResponse.notStarted());
      return;
    }

    _setDomesticOriginList(ApiResponse.loading());
    try {
      final results = await _repo.searchDomesticDestination(trimmed);
      _setDomesticOriginList(ApiResponse.completed(results));
    } catch (e) {
      _setDomesticOriginList(ApiResponse.error(e.toString()));
    }
  }

  /// Cari negara tujuan luar negeri (`destination/international-destination`).
  Future<void> searchInternationalDestinations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _setInternationalDestinationList(ApiResponse.notStarted());
      return;
    }

    _setInternationalDestinationList(ApiResponse.loading());
    try {
      final results = await _repo.searchInternationalDestination(trimmed);
      _setInternationalDestinationList(ApiResponse.completed(results));
    } catch (e) {
      _setInternationalDestinationList(ApiResponse.error(e.toString()));
    }
  }

  /// Hitung ongkir internasional (`calculate/international-cost`).
  Future<void> checkInternationalCost({
    required String originId,
    required String destinationCountryId,
    required int weight,
    required String courier,
    String price = 'lowest',
  }) async {
    _setLoading(true);
    _setInternationalCostList(ApiResponse.loading());
    try {
      final results = await _repo.checkInternationalCost(
        origin: originId,
        destination: destinationCountryId,
        weight: weight,
        courier: courier,
        price: price,
      );
      _setInternationalCostList(ApiResponse.completed(results));
    } catch (e) {
      _setInternationalCostList(ApiResponse.error(e.toString()));
    } finally {
      _setLoading(false);
    }
  }
}
