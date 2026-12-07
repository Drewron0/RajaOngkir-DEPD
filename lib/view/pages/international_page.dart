part of 'pages.dart';

/// Halaman 2 (International): Menggunakan Direct Search Method RajaOngkir
/// (Search Domestic Destination + Search International Destination + Calculate International Cost).
class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late InternationalViewModel internationalViewModel;

  final originSearchController = TextEditingController();
  final destinationSearchController = TextEditingController();
  final weightController = TextEditingController();

  final List<String> internationalCouriers = [
    "pos",
    "jne",
    "lion",
    "ray",
    "expedito",
  ];
  String selectedCourier = "pos";
  String selectedSortPrice = "lowest";

  Timer? _originDebounce;
  Timer? _destinationDebounce;

  @override
  void initState() {
    super.initState();
    internationalViewModel = Provider.of<InternationalViewModel>(
      context,
      listen: false,
    );
  }

  @override
  void dispose() {
    _originDebounce?.cancel();
    _destinationDebounce?.cancel();
    originSearchController.dispose();
    destinationSearchController.dispose();
    weightController.dispose();
    super.dispose();
  }

  void _onOriginQueryChanged(String value) {
    _originDebounce?.cancel();
    _originDebounce = Timer(const Duration(milliseconds: 450), () {
      if (value.trim().length >= 2) {
        internationalViewModel.searchDomesticOrigins(value);
      } else if (value.trim().isEmpty) {
        internationalViewModel.searchDomesticOrigins('');
      }
    });
  }

  void _onDestinationQueryChanged(String value) {
    _destinationDebounce?.cancel();
    _destinationDebounce = Timer(const Duration(milliseconds: 450), () {
      if (value.trim().length >= 2) {
        internationalViewModel.searchInternationalDestinations(value);
      } else if (value.trim().isEmpty) {
        internationalViewModel.searchInternationalDestinations('');
      }
    });
  }

  Widget _buildQuickChips({
    required List<String> suggestions,
    required ValueChanged<String> onTapSuggestion,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: suggestions.map((label) {
        return ActionChip(
          label: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Style.blue800,
            ),
          ),
          backgroundColor: Style.blue50,
          side: BorderSide(color: Style.blue100),
          visualDensity: VisualDensity.compact,
          onPressed: () => onTapSuggestion(label),
        );
      }).toList(),
    );
  }

  Widget _buildSelectedChip({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onClear,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Style.green50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Style.green700.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Style.green700, size: 20),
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
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Style.green700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClear,
            icon: Icon(Icons.close_rounded, size: 18, color: Style.grey500),
            tooltip: 'Hapus pilihan',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Style.grey50,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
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
                        // Kurir internasional + berat + urutan harga
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: selectedCourier,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Kurir',
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                                items: internationalCouriers
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c.toUpperCase()),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => setState(
                                  () => selectedCourier = v ?? "pos",
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: weightController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Berat (gr)',
                                  hintText: '1000',
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedSortPrice,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Urutkan Harga',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'lowest',
                              child: Text('Termurah (lowest)'),
                            ),
                            DropdownMenuItem(
                              value: 'highest',
                              child: Text('Termahal (highest)'),
                            ),
                          ],
                          onChanged: (v) => setState(
                            () => selectedSortPrice = v ?? 'lowest',
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 1: Direct Search Origin (Indonesia)
                        Text(
                          "Origin (Indonesia • Direct Search)",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Style.blue800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Consumer<InternationalViewModel>(
                          builder: (context, vm, _) {
                            final selected = vm.selectedOrigin;
                            if (selected != null) {
                              return _buildSelectedChip(
                                icon: Icons.location_on_rounded,
                                title: selected.label ?? selected.cityName ?? '-',
                                subtitle:
                                    "Origin ID: ${selected.id ?? '-'} • Kode Pos: ${selected.zipCode ?? '-'}",
                                onClear: () => vm.selectOrigin(null),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: originSearchController,
                                  onChanged: _onOriginQueryChanged,
                                  onSubmitted: (v) =>
                                      vm.searchDomesticOrigins(v),
                                  decoration: InputDecoration(
                                    labelText: 'Cari kota / kecamatan asal',
                                    hintText: 'Contoh: Surabaya, Gambir, 60281',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.arrow_forward),
                                      tooltip: 'Cari asal',
                                      onPressed: () => vm.searchDomesticOrigins(
                                        originSearchController.text,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildQuickChips(
                                  suggestions: const [
                                    'Jakarta',
                                    'Surabaya',
                                    'Bandung',
                                    'Yogyakarta',
                                  ],
                                  onTapSuggestion: (text) {
                                    originSearchController.text = text;
                                    vm.searchDomesticOrigins(text);
                                  },
                                ),
                                const SizedBox(height: 8),
                                _buildOriginSearchResults(vm),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Section 2: Direct Search International Destination
                        Text(
                          "Destination (Negara Tujuan • Direct Search)",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Style.blue800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Consumer<InternationalViewModel>(
                          builder: (context, vm, _) {
                            final selected = vm.selectedDestination;
                            if (selected != null) {
                              return _buildSelectedChip(
                                icon: Icons.flag_rounded,
                                title: selected.countryName ?? '-',
                                subtitle:
                                    "Country ID: ${selected.countryId ?? '-'}",
                                onClear: () => vm.selectDestination(null),
                              );
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextField(
                                  controller: destinationSearchController,
                                  onChanged: _onDestinationQueryChanged,
                                  onSubmitted: (v) =>
                                      vm.searchInternationalDestinations(v),
                                  decoration: InputDecoration(
                                    labelText: 'Cari negara tujuan',
                                    hintText:
                                        'Contoh: Japan, Malaysia, Singapore',
                                    prefixIcon: const Icon(Icons.public),
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.arrow_forward),
                                      tooltip: 'Cari negara',
                                      onPressed: () =>
                                          vm.searchInternationalDestinations(
                                            destinationSearchController.text,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildQuickChips(
                                  suggestions: const [
                                    'Japan',
                                    'Malaysia',
                                    'Singapore',
                                    'Australia',
                                  ],
                                  onTapSuggestion: (text) {
                                    destinationSearchController.text = text;
                                    vm.searchInternationalDestinations(text);
                                  },
                                ),
                                const SizedBox(height: 8),
                                _buildDestinationSearchResults(vm),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.flight_takeoff_rounded),
                            onPressed: () {
                              final origin =
                                  internationalViewModel.selectedOrigin;
                              final destination =
                                  internationalViewModel.selectedDestination;
                              final weight =
                                  int.tryParse(weightController.text) ?? 0;

                              if (origin?.id == null ||
                                  destination?.countryId == null ||
                                  weightController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Pilih asal, negara tujuan, dan isi berat terlebih dulu!',
                                    ),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }

                              if (weight <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Berat harus lebih dari 0'),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }

                              internationalViewModel.checkInternationalCost(
                                originId: origin!.id.toString(),
                                destinationCountryId: destination!.countryId!,
                                weight: weight,
                                courier: selectedCourier,
                                price: selectedSortPrice,
                              );
                            },
                            label: Text(
                              "Hitung Ongkir Internasional",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                color: Style.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Card hasil kalkulasi ongkir internasional
                Card(
                  color: Style.blue50,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Consumer<InternationalViewModel>(
                    builder: (context, vm, _) {
                      switch (vm.internationalCostList.status) {
                        case Status.loading:
                          return Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Style.blue800,
                              ),
                            ),
                          );
                        case Status.error:
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: Text(
                                vm.internationalCostList.message ?? 'Error',
                                style: GoogleFonts.poppins(color: Style.red500),
                              ),
                            ),
                          );
                        case Status.completed:
                          final items = vm.internationalCostList.data ?? [];
                          if (items.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: Text(
                                  "Tidak ada layanan pengiriman internasional tersedia.",
                                ),
                              ),
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  4,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 16,
                                      color: Style.blue800,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        "Ketuk kartu untuk melihat kurs, deskripsi, dan detail lengkap.",
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Style.blue800,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 8),
                                itemCount: items.length,
                                itemBuilder: (context, index) =>
                                    CardInternationalCost(items[index]),
                              ),
                            ],
                          );
                        default:
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: Text(
                                "Cari asal & negara tujuan, lalu klik Hitung Ongkir Internasional.",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(color: Style.black),
                              ),
                            ),
                          );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          Consumer<InternationalViewModel>(
            builder: (context, vm, _) {
              if (vm.isLoading) {
                return Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: Center(
                    child: CircularProgressIndicator(color: Style.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOriginSearchResults(InternationalViewModel vm) {
    switch (vm.domesticOriginList.status) {
      case Status.loading:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Style.blue800,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Mencari lokasi asal...',
                style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
              ),
            ],
          ),
        );
      case Status.error:
        return Text(
          vm.domesticOriginList.message ?? 'Gagal mencari lokasi asal',
          style: GoogleFonts.poppins(fontSize: 12, color: Style.red500),
        );
      case Status.completed:
        final results = vm.domesticOriginList.data ?? [];
        if (results.isEmpty) {
          return Text(
            'Lokasi asal tidak ditemukan. Coba kata kunci lain.',
            style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
          );
        }
        return Container(
          constraints: const BoxConstraints(maxHeight: 180),
          decoration: BoxDecoration(
            color: Style.grey50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Style.grey200),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: results.length,
            separatorBuilder: (_, _) => Divider(height: 1, color: Style.grey200),
            itemBuilder: (context, index) {
              final item = results[index];
              return ListTile(
                dense: true,
                leading: Icon(
                  Icons.place_outlined,
                  color: Style.blue800,
                  size: 18,
                ),
                title: Text(
                  item.label ?? item.cityName ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  "ID: ${item.id ?? '-'} • ${item.provinceName ?? '-'}",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Style.grey500,
                  ),
                ),
                onTap: () => vm.selectOrigin(item),
              );
            },
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDestinationSearchResults(InternationalViewModel vm) {
    switch (vm.internationalDestinationList.status) {
      case Status.loading:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Style.blue800,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Mencari negara tujuan...',
                style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
              ),
            ],
          ),
        );
      case Status.error:
        return Text(
          vm.internationalDestinationList.message ?? 'Gagal mencari negara',
          style: GoogleFonts.poppins(fontSize: 12, color: Style.red500),
        );
      case Status.completed:
        final results = vm.internationalDestinationList.data ?? [];
        if (results.isEmpty) {
          return Text(
            'Negara tujuan tidak ditemukan. Coba gunakan nama bahasa Inggris.',
            style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
          );
        }
        return Container(
          constraints: const BoxConstraints(maxHeight: 180),
          decoration: BoxDecoration(
            color: Style.grey50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Style.grey200),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: results.length,
            separatorBuilder: (_, _) => Divider(height: 1, color: Style.grey200),
            itemBuilder: (context, index) {
              final item = results[index];
              return ListTile(
                dense: true,
                leading: Icon(
                  Icons.flag_outlined,
                  color: Style.blue800,
                  size: 18,
                ),
                title: Text(
                  item.countryName ?? '-',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  "Country ID: ${item.countryId ?? '-'}",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Style.grey500,
                  ),
                ),
                onTap: () => vm.selectDestination(item),
              );
            },
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
