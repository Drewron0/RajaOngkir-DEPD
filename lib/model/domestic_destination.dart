part of 'model.dart';

/// Model data hasil endpoint Direct Search Domestic Destination (`destination/domestic-destination`).
class DomesticDestination extends Equatable {
  final int? id;
  final String? label;
  final String? provinceName;
  final String? cityName;
  final String? districtName;
  final String? subdistrictName;
  final String? zipCode;

  const DomesticDestination({
    this.id,
    this.label,
    this.provinceName,
    this.cityName,
    this.districtName,
    this.subdistrictName,
    this.zipCode,
  });

  factory DomesticDestination.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    return DomesticDestination(
      id: rawId is int ? rawId : int.tryParse(rawId?.toString() ?? ''),
      label: json['label'] as String?,
      provinceName:
          (json['province_name'] ?? json['province']) as String?,
      cityName: (json['city_name'] ?? json['city']) as String?,
      districtName:
          (json['district_name'] ?? json['district']) as String?,
      subdistrictName:
          (json['subdistrict_name'] ?? json['subdistrict']) as String?,
      zipCode: json['zip_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'province_name': provinceName,
    'city_name': cityName,
    'district_name': districtName,
    'subdistrict_name': subdistrictName,
    'zip_code': zipCode,
  };

  @override
  List<Object?> get props => [
    id,
    label,
    provinceName,
    cityName,
    districtName,
    subdistrictName,
    zipCode,
  ];
}
