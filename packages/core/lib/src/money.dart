import 'package:intl/intl.dart';

/// Formats integer fils as dirhams. Western digits are used in both languages.
String formatAed(int fils, String languageCode) {
  final amount = NumberFormat('#,##0.00', 'en').format(fils / 100);
  return languageCode == 'ar' ? '$amount د.إ' : 'AED $amount';
}
