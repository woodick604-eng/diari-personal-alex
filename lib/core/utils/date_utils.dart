// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

class DiaryDateUtils {
  DiaryDateUtils._();

  /// Clau del dia en format YYYY-MM-DD (ex: "2024-03-15")
  static String dayKey(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  /// Clau del dia d'avui
  static String todayKey() => dayKey(DateTime.now());

  /// Parseja una clau de dia a DateTime
  static DateTime parseDay(String key) {
    return DateFormat('yyyy-MM-dd').parse(key);
  }

  /// Format capçalera del dia (ex: "Dissabte, 15 de març de 2024")
  static String formatDayHeader(DateTime dt) {
    return DateFormat("EEEE, d 'de' MMMM 'de' yyyy", 'ca').format(dt);
  }

  /// Format hora curta (ex: "14:35")
  static String formatTime(DateTime dt) {
    return DateFormat('HH:mm').format(dt);
  }

  /// Format complet (ex: "15/03/2024 a les 14:35")
  static String formatFull(DateTime dt) {
    return DateFormat("dd/MM/yyyy 'a les' HH:mm", 'ca').format(dt);
  }

  /// Retorna si dos DateTime corresponen al mateix dia
  static bool sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Inici del dia (00:00:00)
  static DateTime startOfDay(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }

  /// Final del dia (23:59:59)
  static DateTime endOfDay(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);
  }
}
