part of 'pages.dart';

/// Halaman 1 (Domestic): Menggunakan Step-by-Step Method RajaOngkir
/// (Search Province -> Search City -> District Calculate Cost).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomeViewModel homeViewModel;

  // Controller untuk input berat barang
  final weightController = TextEditingController();

  // Daftar pilihan kurir yang tersedia
  final List<String> courierOptions = ["jne", "pos", "tiki", "lion", "sicepat"];
  String selectedCourier = "jne";

  // ID provinsi dan kota untuk lokasi asal dan tujuan
  int? selectedProvinceOriginId;
  int? selectedCityOriginId;
  int? selectedProvinceDestinationId;
  int? selectedCityDestinationId;

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  Widget _buildCityDropdown({
    required ApiResponse<List<City>> cityResponse,
    required int? selectedCityId,
    required ValueChanged<int?> onChanged,
  }) {
    if (cityResponse.status == Status.notStarted) {
      return Text(
        'Pilih provinsi dulu',
        style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
      );
    }

    if (cityResponse.status == Status.loading) {
      return SizedBox(
        height: 40,
        child: Center(
          child: CircularProgressIndicator(color: Style.blue800),
        ),
      );
    }

    if (cityResponse.status == Status.error) {
      return Text(
        cityResponse.message ?? 'Error',
        style: GoogleFonts.poppins(color: Style.red500, fontSize: 12),
      );
    }

    if (cityResponse.status == Status.completed) {
      final cities = cityResponse.data ?? [];
      if (cities.isEmpty) {
        return Text(
          'Tidak ada kota',
          style: GoogleFonts.poppins(fontSize: 12, color: Style.grey500),
        );
      }

      final validIds = cities.map((c) => c.id).toSet();
      final validValue = validIds.contains(selectedCityId)
          ? selectedCityId
          : null;

      return DropdownButton<int>(
        isExpanded: true,
        value: validValue,
        hint: const Text('Pilih kota'),
        items: cities
            .map(
              (c) => DropdownMenuItem<int>(
                value: c.id,
                child: Text(c.name ?? '', overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
      );
    }

    return const SizedBox.shrink();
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
                // Card untuk form input data pengiriman domestik
                Card(
                  color: Style.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Section pilihan kurir dan berat barang
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: selectedCourier,
                                items: courierOptions
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(c.toUpperCase()),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => setState(
                                  () => selectedCourier = v ?? "jne",
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextField(
                                controller: weightController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Berat (gr)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Section Origin (Asal pengiriman)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Origin",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Style.blue800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Consumer<HomeViewModel>(
                                builder: (context, vm, _) {
                                  if (vm.provinceList.status ==
                                      Status.loading) {
                                    return SizedBox(
                                      height: 40,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: Style.blue800,
                                        ),
                                      ),
                                    );
                                  }
                                  if (vm.provinceList.status == Status.error) {
                                    return Text(
                                      vm.provinceList.message ?? 'Error',
                                      style: GoogleFonts.poppins(
                                        color: Style.red500,
                                        fontSize: 12,
                                      ),
                                    );
                                  }

                                  final provinces = vm.provinceList.data ?? [];
                                  if (provinces.isEmpty) {
                                    return const Text('Tidak ada provinsi');
                                  }

                                  return DropdownButton<int>(
                                    isExpanded: true,
                                    value: selectedProvinceOriginId,
                                    hint: const Text('Pilih provinsi'),
                                    items: provinces
                                        .map(
                                          (p) => DropdownMenuItem<int>(
                                            value: p.id,
                                            child: Text(
                                              p.name ?? '',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (newId) {
                                      setState(() {
                                        selectedProvinceOriginId = newId;
                                        selectedCityOriginId = null;
                                      });
                                      if (newId != null) {
                                        vm.getCityOriginList(newId);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Consumer<HomeViewModel>(
                                builder: (context, vm, _) => _buildCityDropdown(
                                  cityResponse: vm.cityOriginList,
                                  selectedCityId: selectedCityOriginId,
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityOriginId = newId;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Section Destination (Tujuan pengiriman)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Destination",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Style.blue800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Consumer<HomeViewModel>(
                                builder: (context, vm, _) {
                                  if (vm.provinceList.status ==
                                      Status.loading) {
                                    return SizedBox(
                                      height: 40,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: Style.blue800,
                                        ),
                                      ),
                                    );
                                  }
                                  if (vm.provinceList.status == Status.error) {
                                    return Text(
                                      vm.provinceList.message ?? 'Error',
                                      style: GoogleFonts.poppins(
                                        color: Style.red500,
                                        fontSize: 12,
                                      ),
                                    );
                                  }

                                  final provinces = vm.provinceList.data ?? [];
                                  if (provinces.isEmpty) {
                                    return const Text('Tidak ada provinsi');
                                  }

                                  return DropdownButton<int>(
                                    isExpanded: true,
                                    value: selectedProvinceDestinationId,
                                    hint: const Text('Pilih provinsi'),
                                    items: provinces
                                        .map(
                                          (p) => DropdownMenuItem<int>(
                                            value: p.id,
                                            child: Text(
                                              p.name ?? '',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (newId) {
                                      setState(() {
                                        selectedProvinceDestinationId = newId;
                                        selectedCityDestinationId = null;
                                      });
                                      if (newId != null) {
                                        vm.getCityDestinationList(newId);
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Consumer<HomeViewModel>(
                                builder: (context, vm, _) => _buildCityDropdown(
                                  cityResponse: vm.cityDestinationList,
                                  selectedCityId: selectedCityDestinationId,
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedCityDestinationId = newId;
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              if (selectedCityOriginId != null &&
                                  selectedCityDestinationId != null &&
                                  weightController.text.isNotEmpty &&
                                  selectedCourier.isNotEmpty) {
                                final weight =
                                    int.tryParse(weightController.text) ?? 0;
                                if (weight <= 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Berat harus lebih dari 0'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  return;
                                }
                                homeViewModel.checkShipmentCost(
                                  selectedCityOriginId!.toString(),
                                  "city",
                                  selectedCityDestinationId!.toString(),
                                  "city",
                                  weight,
                                  selectedCourier,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Lengkapi semua field!'),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                              }
                            },
                            child: Text(
                              "Hitung Ongkir",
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
                // Card hasil ongkir domestik
                Card(
                  color: Style.blue50,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Consumer<HomeViewModel>(
                    builder: (context, vm, _) {
                      switch (vm.costList.status) {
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
                                vm.costList.message ?? 'Error',
                                style: GoogleFonts.poppins(color: Style.red500),
                              ),
                            ),
                          );
                        case Status.completed:
                          if (vm.costList.data == null ||
                              vm.costList.data!.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: Text("Tidak ada data ongkir."),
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
                                        "Ketuk kartu layanan untuk melihat detail & deskripsi.",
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
                                itemCount: vm.costList.data?.length ?? 0,
                                itemBuilder: (context, index) => CardCost(
                                  vm.costList.data!.elementAt(index),
                                ),
                              ),
                            ],
                          );
                        default:
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Center(
                              child: Text(
                                "Pilih kota dan klik Hitung Ongkir terlebih dulu.",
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
          // Overlay loading semi-transparan untuk proses cek ongkir
          Consumer<HomeViewModel>(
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
}
