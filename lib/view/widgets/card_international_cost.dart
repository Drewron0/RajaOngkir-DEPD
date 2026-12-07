part of 'widgets.dart';

/// Kartu hasil perhitungan ongkos kirim internasional (`InternationalCost`).
/// Ketika diklik, menampilkan detail lengkap melalui [BottomSheetsInternationalCost].
class CardInternationalCost extends StatelessWidget {
  final InternationalCost cost;

  const CardInternationalCost(this.cost, {super.key});

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BottomSheetsInternationalCost(cost: cost),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = cost.currency ?? 'IDR';

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Style.blue800.withValues(alpha: 0.35)),
      ),
      margin: const EdgeInsetsDirectional.symmetric(
        vertical: 6,
        horizontal: 12,
      ),
      color: Style.white,
      child: InkWell(
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Style.blue50,
                radius: 22,
                child: Icon(Icons.flight_takeoff_rounded, color: Style.blue800),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${cost.name ?? '-'}: ${cost.service ?? '-'}",
                      style: GoogleFonts.poppins(
                        color: Style.blue800,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Biaya: ${CostFormatters.formatCurrency(cost.cost, currency: currency)}",
                      style: GoogleFonts.poppins(
                        color: Style.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Estimasi: ${CostFormatters.formatEtd(cost.etd)}",
                      style: GoogleFonts.poppins(
                        color: Style.green700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: Style.blue800),
            ],
          ),
        ),
      ),
    );
  }
}
