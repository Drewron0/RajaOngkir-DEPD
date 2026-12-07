part of 'model.dart';

/// Model data hasil endpoint Calculate International Cost (`calculate/international-cost`).
class InternationalCost extends Equatable {
  final String? name;
  final String? code;
  final String? service;
  final String? description;
  final String? currency;
  final int? cost;
  final String? etd;
  final String? currencyUpdatedAt;
  final double? currencyValue;

  const InternationalCost({
    this.name,
    this.code,
    this.service,
    this.description,
    this.currency,
    this.cost,
    this.etd,
    this.currencyUpdatedAt,
    this.currencyValue,
  });

  factory InternationalCost.fromJson(Map<String, dynamic> json) {
    final rawCost = json['cost'];
    final rawCurrencyValue = json['currency_value'];
    return InternationalCost(
      name: json['name'] as String?,
      code: json['code'] as String?,
      service: json['service'] as String?,
      description: json['description'] as String?,
      currency: json['currency'] as String?,
      cost: rawCost is int
          ? rawCost
          : (rawCost is num
                ? rawCost.round()
                : int.tryParse(rawCost?.toString() ?? '')),
      etd: json['etd'] as String?,
      currencyUpdatedAt: json['currency_updated_at'] as String?,
      currencyValue: rawCurrencyValue is num
          ? rawCurrencyValue.toDouble()
          : double.tryParse(rawCurrencyValue?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'service': service,
    'description': description,
    'currency': currency,
    'cost': cost,
    'etd': etd,
    'currency_updated_at': currencyUpdatedAt,
    'currency_value': currencyValue,
  };

  @override
  List<Object?> get props => [
    name,
    code,
    service,
    description,
    currency,
    cost,
    etd,
    currencyUpdatedAt,
    currencyValue,
  ];
}
