part of 'widgets.dart';

/// Widget kartu untuk menampilkan ringkasan biaya pengiriman domestik.
/// Ketika diklik, membuka [BottomSheetsCost] dengan seluruh atribut respons API.
class CardCost extends StatefulWidget {
  final Costs cost;
  const CardCost(this.cost, {super.key});

  @override
  State<CardCost> createState() => _CardCostState();
}

class _CardCostState extends State<CardCost> {
  void _showDetailBottomSheet(BuildContext context, Costs cost) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BottomSheetsCost(cost: cost),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Costs cost = widget.cost;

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
        onTap: () => _showDetailBottomSheet(context, cost),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Style.blue50,
                radius: 22,
                child: Icon(Icons.local_shipping, color: Style.blue800),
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
                      "Biaya: ${CostFormatters.formatCurrency(cost.cost)}",
                      style: GoogleFonts.poppins(
                        color: Style.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Estimasi sampai: ${CostFormatters.formatEtd(cost.etd)}",
                      style: GoogleFonts.poppins(
                        color: Style.green700,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Style.blue800,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
