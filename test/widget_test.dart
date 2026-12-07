import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:depd_mvvm_2025/data/app_exception.dart';
import 'package:depd_mvvm_2025/data/network/base_api_service.dart';
import 'package:depd_mvvm_2025/data/response/api_response.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/repository/international_repository.dart';
import 'package:depd_mvvm_2025/view/pages/pages.dart';
import 'package:depd_mvvm_2025/view/widgets/widgets.dart';
import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:depd_mvvm_2025/viewmodel/international_viewmodel.dart';

class _FakeApiService implements BaseApiServices {
  String? lastGetEndpoint;
  Map<String, dynamic>? lastGetParams;
  String? lastPostEndpoint;
  dynamic lastPostData;

  dynamic Function(String endpoint, Map<String, dynamic>? params)? onGet;
  dynamic Function(String endpoint, dynamic data)? onPost;

  @override
  Future<dynamic> getApiResponse(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    lastGetEndpoint = endpoint;
    lastGetParams = queryParameters;
    if (onGet != null) {
      return onGet!(endpoint, queryParameters);
    }
    return {
      'meta': {'code': 200, 'status': 'success', 'message': 'OK'},
      'data': [],
    };
  }

  @override
  Future<dynamic> postApiResponse(String url, dynamic data) async {
    lastPostEndpoint = url;
    lastPostData = data;
    if (onPost != null) {
      return onPost!(url, data);
    }
    return {
      'meta': {'code': 200, 'status': 'success', 'message': 'OK'},
      'data': [],
    };
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Model parsing', () {
    test('DomesticDestination and InternationalDestination fromJson/toJson', () {
      final domestic = DomesticDestination.fromJson({
        'id': 31711,
        'label': 'Gambir, Jakarta Pusat, DKI Jakarta 10110',
        'province_name': 'DKI Jakarta',
        'city_name': 'Jakarta Pusat',
        'district_name': 'Gambir',
        'subdistrict_name': 'Gambir',
        'zip_code': '10110',
      });
      expect(domestic.id, 31711);
      expect(domestic.label, contains('Gambir'));
      expect(domestic.toJson()['zip_code'], '10110');

      final intlDest = InternationalDestination.fromJson({
        'country_id': '50',
        'country_name': 'Japan',
      });
      expect(intlDest.countryId, '50');
      expect(intlDest.countryName, 'Japan');
    });

    test('InternationalCost fromJson handles num/int values', () {
      final cost = InternationalCost.fromJson({
        'name': 'Pos Indonesia',
        'code': 'pos',
        'service': 'EMS',
        'description': 'Express Mail Service (EMS)',
        'currency': 'IDR',
        'cost': 350000,
        'etd': '3-7 Days',
        'currency_updated_at': '2026-06-01 10:00:00',
        'currency_value': 1,
      });
      expect(cost.name, 'Pos Indonesia');
      expect(cost.service, 'EMS');
      expect(cost.description, 'Express Mail Service (EMS)');
      expect(cost.cost, 350000);
      expect(cost.currencyValue, 1.0);
    });
  });

  group('InternationalViewModel & Repository', () {
    test('searches domestic origin, international destination, and calculates cost', () async {
      final fakeApi = _FakeApiService()
        ..onGet = (endpoint, params) {
          if (endpoint == 'destination/domestic-destination') {
            return {
              'meta': {'code': 200, 'status': 'success', 'message': 'OK'},
              'data': [
                {
                  'id': 1391,
                  'label': 'Gubeng, Surabaya, Jawa Timur 60281',
                  'province_name': 'Jawa Timur',
                  'city_name': 'Surabaya',
                  'zip_code': '60281',
                },
              ],
            };
          }
          if (endpoint == 'destination/international-destination') {
            return {
              'meta': {'code': 200, 'status': 'success', 'message': 'OK'},
              'data': [
                {'country_id': '50', 'country_name': 'Japan'},
              ],
            };
          }
          throw Exception('Unexpected endpoint: $endpoint');
        }
        ..onPost = (endpoint, data) {
          return {
            'meta': {'code': 200, 'status': 'success', 'message': 'OK'},
            'data': [
              {
                'name': 'Pos Indonesia',
                'code': 'pos',
                'service': 'EMS',
                'description': 'Express Mail Service',
                'currency': 'IDR',
                'cost': 450000,
                'etd': '4-6 Days',
                'currency_updated_at': '2026-12-01 09:00:00',
                'currency_value': 1,
              },
            ],
          };
        };

      final repo = InternationalRepository(apiServices: fakeApi);
      final vm = InternationalViewModel(repository: repo);

      await vm.searchDomesticOrigins('Surabaya');
      expect(vm.domesticOriginList.status, Status.completed);
      expect(vm.domesticOriginList.data!.first.id, 1391);
      expect(fakeApi.lastGetParams?['search'], 'Surabaya');

      await vm.searchInternationalDestinations('Japan');
      expect(vm.internationalDestinationList.status, Status.completed);
      expect(vm.internationalDestinationList.data!.first.countryId, '50');

      await vm.checkInternationalCost(
        originId: '1391',
        destinationCountryId: '50',
        weight: 1000,
        courier: 'pos',
      );
      expect(vm.internationalCostList.status, Status.completed);
      expect(vm.internationalCostList.data!.first.service, 'EMS');
      expect(fakeApi.lastPostEndpoint, 'calculate/international-cost');
    });

    test('returns empty list when destination search returns 404', () async {
      final fakeApi = _FakeApiService()
        ..onGet = (_, _) => throw NotFoundException('Data not found');
      final repo = InternationalRepository(apiServices: fakeApi);

      final result = await repo.searchInternationalDestination('Atlantis');
      expect(result, isEmpty);
    });
  });

  group('UI widgets and navigation', () {
    testWidgets('Tapping CardCost opens BottomSheetsCost with all API fields including description', (
      WidgetTester tester,
    ) async {
      const sampleCost = Costs(
        name: 'Jalur Nugraha Ekakurir (JNE)',
        code: 'jne',
        service: 'REG',
        description: 'Layanan Reguler',
        cost: 22000,
        etd: '2-3 day',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CardCost(sampleCost)),
        ),
      );

      await tester.tap(find.byType(CardCost));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheetsCost), findsOneWidget);
      expect(find.text('key: name'), findsOneWidget);
      expect(find.text('key: code'), findsOneWidget);
      expect(find.text('key: service'), findsOneWidget);
      expect(find.text('key: description'), findsOneWidget);
      expect(find.text('Layanan Reguler'), findsOneWidget);
      expect(find.text('key: cost'), findsOneWidget);
      expect(find.text('key: etd'), findsOneWidget);
    });

    testWidgets('MainPage displays 3-tab BottomNavigationBar and switches pages', (
      WidgetTester tester,
    ) async {
      final homeVm = HomeViewModel()
        ..setProvinceList(
          ApiResponse.completed([const Province(id: 11, name: 'Jawa Timur')]),
        );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeVm),
            ChangeNotifierProvider(create: (_) => InternationalViewModel()),
          ],
          child: const MaterialApp(home: MainPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Domestic'), findsOneWidget);
      expect(find.text('International'), findsOneWidget);
      expect(find.text('Tools'), findsOneWidget);
      expect(find.text('Domestic Shipping'), findsOneWidget);

      await tester.tap(find.text('International'));
      await tester.pumpAndSettle();
      expect(find.text('International Shipping'), findsOneWidget);
      expect(find.text('Hitung Ongkir Internasional'), findsOneWidget);

      await tester.tap(find.text('Tools'));
      await tester.pumpAndSettle();
      expect(find.text('Shipping Tools & Guide'), findsOneWidget);
      expect(find.text('Kalkulator Berat Volumetrik'), findsOneWidget);
    });

    testWidgets('ToolsPage volumetric calculator computes chargeable weight', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: ToolsPage()));

      await tester.enterText(find.widgetWithText(TextField, 'Panjang (cm)'), '30');
      await tester.enterText(find.widgetWithText(TextField, 'Lebar (cm)'), '20');
      await tester.enterText(find.widgetWithText(TextField, 'Tinggi (cm)'), '10');
      await tester.enterText(
        find.widgetWithText(TextField, 'Berat Aktual (gr)'),
        '500',
      );

      await tester.tap(find.text('Hitung Berat Volumetrik'));
      await tester.pumpAndSettle();

      // (30 * 20 * 10) / 6000 = 1.0 kg = 1000 gr
      expect(find.text('1000 gr (1.00 kg)'), findsOneWidget);
      expect(find.text('1000 gr'), findsOneWidget);
    });
  });
}
