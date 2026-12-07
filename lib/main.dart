import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:depd_mvvm_2025/shared/style.dart';
import 'package:depd_mvvm_2025/view/pages/pages.dart';
import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:depd_mvvm_2025/viewmodel/international_viewmodel.dart';

Future<void> main() async {
  // Memastikan binding Flutter sudah diinisialisasi sebelum menjalankan aplikasi
  WidgetsFlutterBinding.ensureInitialized();
  // Memuat file .env sebelum diakses widget
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {
    // Tetap jalankan aplikasi bila .env belum tersedia
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = Theme.of(context).textTheme;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => InternationalViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter x RajaOngkir API',
        theme: ThemeData(
          primaryColor: Style.blue800,
          scaffoldBackgroundColor: Style.grey50,
          textTheme: GoogleFonts.poppinsTextTheme(
            baseTextTheme,
          ).apply(bodyColor: Style.black, displayColor: Style.black),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.all<Color>(Style.blue800),
              foregroundColor: WidgetStateProperty.all<Color>(Style.white),
              padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
                const EdgeInsets.all(16),
              ),
              shape: WidgetStateProperty.all<OutlinedBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: Style.blue800),
          ),
          inputDecorationTheme: InputDecorationTheme(
            labelStyle: GoogleFonts.poppins(color: Style.grey500, fontSize: 13),
            floatingLabelStyle: GoogleFonts.poppins(
              color: Style.blue800,
              fontWeight: FontWeight.w600,
            ),
            hintStyle: GoogleFonts.poppins(color: Style.grey500, fontSize: 13),
            iconColor: Style.grey500,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Style.grey200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Style.blue800, width: 2),
            ),
          ),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const MainPage(),
          '/domestic': (context) => const MainPage(initialIndex: 0),
          '/international': (context) => const MainPage(initialIndex: 1),
          '/tools': (context) => const MainPage(initialIndex: 2),
        },
      ),
    );
  }
}
