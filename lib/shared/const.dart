part of 'shared.dart';

class Const {
  static String baseUrl = "rajaongkir.komerce.id";
  static String subUrl = "/api/v1/";

  /// Membaca API key dari `.env` (mendukung `API_KEY_3`, `API_KEY`, `API_KEY_1`, `API_KEY_2`).
  static String get apiKey {
    if (!dotenv.isInitialized) return "";
    return dotenv.env['API_KEY_3'] ??
        dotenv.env['API_KEY'] ??
        dotenv.env['API_KEY_1'] ??
        dotenv.env['API_KEY_2'] ??
        "";
  }
}
