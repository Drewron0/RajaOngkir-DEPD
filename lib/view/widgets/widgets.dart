import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:depd_mvvm_2025/model/model.dart';
import 'package:depd_mvvm_2025/shared/style.dart';

part 'card_cost.dart';
part 'bottom_sheets_cost.dart';
part 'card_international_cost.dart';
part 'bottom_sheets_international_cost.dart';

/// Helper bersama untuk memformat biaya & estimasi pengiriman pada widget ongkir.
class CostFormatters {
  static String formatCurrency(int? value, {String currency = 'IDR'}) {
    if (value == null) return currency == 'IDR' ? 'Rp0,00' : '$currency 0';
    if (currency.toUpperCase() == 'IDR') {
      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp',
        decimalDigits: 2,
      );
      return formatter.format(value);
    }
    final formatter = NumberFormat.decimalPattern('en_US');
    return '${currency.toUpperCase()} ${formatter.format(value)}';
  }

  static String formatEtd(String? etd) {
    if (etd == null || etd.trim().isEmpty) return '-';
    return etd
        .replaceAll('Days', 'hari')
        .replaceAll('days', 'hari')
        .replaceAll('Day', 'hari')
        .replaceAll('day', 'hari');
  }
}

/// Baris key-value yang digunakan ulang di dalam modal bottom sheet detail ongkir.
class _CostDetailRow extends StatelessWidget {
  final String label;
  final String apiKeyName;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  const _CostDetailRow({
    required this.label,
    required this.apiKeyName,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: emphasize ? Style.blue50 : Style.grey50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: emphasize ? Style.blue100 : Style.grey200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Style.grey500,
                  ),
                ),
                Text(
                  apiKeyName,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Style.grey500.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value.isNotEmpty ? value : '-',
              textAlign: TextAlign.right,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? Style.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
