part of 'pages.dart';

/// Halaman utama dengan BottomNavigationBar untuk berpindah antara:
/// 1. Domestic (Step-by-Step Method)
/// 2. International (Direct Search Method)
/// 3. Tools (Kalkulator Berat Volumetrik & Panduan Kurir)
class MainPage extends StatefulWidget {
  final int initialIndex;

  const MainPage({super.key, this.initialIndex = 0});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int _currentIndex;

  static const List<String> _titles = [
    'Domestic Shipping',
    'International Shipping',
    'Shipping Tools & Guide',
  ];

  static const List<String> _subtitles = [
    'RajaOngkir • Step-by-Step Method',
    'RajaOngkir • Direct Search Method',
    'Volumetric Calculator & Courier Info',
  ];

  final List<Widget> _pages = const [
    HomePage(),
    InternationalPage(),
    ToolsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _pages.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Style.blue800,
        foregroundColor: Style.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titles[_currentIndex],
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Style.white,
              ),
            ),
            Text(
              _subtitles[_currentIndex],
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Style.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex) return;
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Style.white,
        selectedItemColor: Style.blue800,
        unselectedItemColor: Style.grey500,
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            activeIcon: Icon(Icons.local_shipping_rounded),
            label: 'Domestic',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.public_outlined),
            activeIcon: Icon(Icons.public_rounded),
            label: 'International',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate_outlined),
            activeIcon: Icon(Icons.calculate_rounded),
            label: 'Tools',
          ),
        ],
      ),
    );
  }
}
