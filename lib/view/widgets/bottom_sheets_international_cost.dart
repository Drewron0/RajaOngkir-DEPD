part of 'widgets.dart';

/// Modal Bottom Sheet untuk menampilkan seluruh atribut respons API
/// Calculate International Cost (`name`, `code`, `service`, `description`,
/// `currency`, `cost`, `etd`, `currency_updated_at`, `currency_value`).
class BottomSheetsInternationalCost extends StatelessWidget {
  final InternationalCost cost;

  const BottomSheetsInternationalCost({super.key, required this.cost});

  @override
  Widget build(BuildContext context) {
    final currency = cost.currency ?? 'IDR';

    return Container(
      decoration: BoxDecoration(
        color: Style.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewPadding.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Style.grey200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Style.blue50,
                  child: Icon(
                    Icons.public_rounded,
                    color: Style.blue800,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cost.name ?? '-',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Style.blue800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${(cost.code ?? '-').toUpperCase()} • ${cost.service ?? '-'}",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Style.grey500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: Style.grey500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: Style.grey200, height: 1),
            const SizedBox(height: 16),
            Text(
              "Detail Pengiriman Internasional",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Style.black,
              ),
            ),
            const SizedBox(height: 10),
            _CostDetailRow(
              label: "Nama Kurir",
              apiKeyName: "key: name",
              value: cost.name ?? '-',
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Kode Kurir",
              apiKeyName: "key: code",
              value: (cost.code ?? '-').toUpperCase(),
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Nama Layanan",
              apiKeyName: "key: service",
              value: cost.service ?? '-',
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Deskripsi",
              apiKeyName: "key: description",
              value: (cost.description != null && cost.description!.isNotEmpty)
                  ? cost.description!
                  : '-',
              emphasize: true,
              valueColor: Style.blue800,
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Mata Uang",
              apiKeyName: "key: currency",
              value: currency,
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Biaya Pengiriman",
              apiKeyName: "key: cost",
              value: CostFormatters.formatCurrency(cost.cost, currency: currency),
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Estimasi Pengiriman",
              apiKeyName: "key: etd",
              value: CostFormatters.formatEtd(cost.etd),
              valueColor: Style.green700,
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Nilai Kurs",
              apiKeyName: "key: currency_value",
              value: cost.currencyValue?.toString() ?? '-',
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Pembaruan Kurs",
              apiKeyName: "key: currency_updated_at",
              value: (cost.currencyUpdatedAt != null &&
                      cost.currencyUpdatedAt!.isNotEmpty)
                  ? cost.currencyUpdatedAt!
                  : '-',
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Style.blue800,
                  foregroundColor: Style.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  "Tutup",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
