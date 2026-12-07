part of 'widgets.dart';

/// Modal Bottom Sheet untuk menampilkan seluruh atribut respons API
/// District Calculate Cost (`name`, `code`, `service`, `description`, `cost`, `etd`).
class BottomSheetsCost extends StatelessWidget {
  final Costs cost;

  const BottomSheetsCost({super.key, required this.cost});

  @override
  Widget build(BuildContext context) {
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
            // Drag handle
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
            // Header kurir + tombol tutup
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Style.blue50,
                  child: Icon(
                    Icons.local_shipping_rounded,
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Style.blue50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              (cost.code ?? '-').toUpperCase(),
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Style.blue800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Layanan ${cost.service ?? '-'}",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Style.grey500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: Style.grey500),
                  tooltip: 'Tutup',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: Style.grey200, height: 1),
            const SizedBox(height: 16),
            Text(
              "Detail Layanan Pengiriman",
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
              label: "Biaya Pengiriman",
              apiKeyName: "key: cost",
              value: CostFormatters.formatCurrency(cost.cost),
              valueColor: Style.black,
            ),
            const SizedBox(height: 8),
            _CostDetailRow(
              label: "Estimasi Pengiriman",
              apiKeyName: "key: etd",
              value: CostFormatters.formatEtd(cost.etd),
              valueColor: Style.green700,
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
