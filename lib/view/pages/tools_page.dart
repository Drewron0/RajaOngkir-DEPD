part of 'pages.dart';

/// Halaman 3 (Tools): Kalkulator Berat Volumetrik & Panduan Kurir RajaOngkir.
class ToolsPage extends StatefulWidget {
  const ToolsPage({super.key});

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  final lengthController = TextEditingController();
  final widthController = TextEditingController();
  final heightController = TextEditingController();
  final actualWeightController = TextEditingController();

  int divisor = 6000;
  double? volumetricGrams;
  double? actualGrams;
  double? chargeableGrams;

  @override
  void dispose() {
    lengthController.dispose();
    widthController.dispose();
    heightController.dispose();
    actualWeightController.dispose();
    super.dispose();
  }

  void _calculateVolumetric() {
    final p = double.tryParse(lengthController.text.replaceAll(',', '.')) ?? 0;
    final l = double.tryParse(widthController.text.replaceAll(',', '.')) ?? 0;
    final t = double.tryParse(heightController.text.replaceAll(',', '.')) ?? 0;
    final actual =
        double.tryParse(actualWeightController.text.replaceAll(',', '.')) ?? 0;

    if (p <= 0 || l <= 0 || t <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi panjang, lebar, dan tinggi paket (> 0 cm)!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final volKg = (p * l * t) / divisor;
    final volGr = volKg * 1000;
    final chargeable = max(actual, volGr);

    setState(() {
      volumetricGrams = volGr;
      actualGrams = actual;
      chargeableGrams = chargeable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Style.grey50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kalkulator Berat Volumetrik
            Card(
              color: Style.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Style.blue50,
                          child: Icon(
                            Icons.inventory_2_outlined,
                            color: Style.blue800,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Kalkulator Berat Volumetrik",
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Style.blue800,
                                ),
                              ),
                              Text(
                                "Hitung berat terhitung sebelum cek ongkir",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Style.grey500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: lengthController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Panjang (cm)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: widthController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Lebar (cm)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: heightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Tinggi (cm)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: actualWeightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Berat Aktual (gr)',
                              hintText: '1000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: divisor,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Pembagi',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 6000,
                                child: Text('6000 (Darat)'),
                              ),
                              DropdownMenuItem(
                                value: 5000,
                                child: Text('5000 (Udara/Intl)'),
                              ),
                            ],
                            onChanged: (v) => setState(() => divisor = v ?? 6000),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.calculate_rounded),
                        onPressed: _calculateVolumetric,
                        label: Text(
                          "Hitung Berat Volumetrik",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Style.white,
                          ),
                        ),
                      ),
                    ),
                    if (chargeableGrams != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Style.blue50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Style.blue100),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildMetricLine(
                              "Berat Volumetrik",
                              "${volumetricGrams!.round()} gr (${(volumetricGrams! / 1000).toStringAsFixed(2)} kg)",
                            ),
                            const SizedBox(height: 6),
                            _buildMetricLine(
                              "Berat Aktual",
                              "${actualGrams!.round()} gr (${(actualGrams! / 1000).toStringAsFixed(2)} kg)",
                            ),
                            Divider(color: Style.blue100, height: 16),
                            _buildMetricLine(
                              "Berat Terhitung (Chargeable)",
                              "${chargeableGrams!.round()} gr",
                              highlight: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Panduan Kurir & Arsitektur Endpoint
            Card(
              color: Style.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Referensi Endpoint RajaOngkir API V2",
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Style.blue800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildGuideTile(
                      icon: Icons.account_tree_outlined,
                      title: "Step-by-Step Method (Halaman Domestic)",
                      subtitle:
                          "Search Province → Search City → District Calculate Cost. Cocok untuk form dropdown bertingkat.",
                    ),
                    const SizedBox(height: 10),
                    _buildGuideTile(
                      icon: Icons.travel_explore_rounded,
                      title: "Direct Search Method (Halaman International)",
                      subtitle:
                          "Search Domestic Destination + Search International Destination → Calculate International Cost. Cocok untuk pencarian cepat berbasis kata kunci.",
                    ),
                    const SizedBox(height: 10),
                    _buildGuideTile(
                      icon: Icons.local_shipping_outlined,
                      title: "Kurir yang Didukung",
                      subtitle:
                          "Domestik: JNE, POS, TIKI, Lion Parcel, SiCepat.\nInternasional: POS Indonesia, JNE, Lion Parcel, Rayspeed Asia (RAY), Expedito.",
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricLine(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            color: highlight ? Style.blue800 : Style.grey800,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: highlight ? 14 : 12,
            fontWeight: FontWeight.w700,
            color: highlight ? Style.blue800 : Style.black,
          ),
        ),
      ],
    );
  }

  Widget _buildGuideTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Style.grey50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Style.grey200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Style.blue800, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Style.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Style.grey500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
