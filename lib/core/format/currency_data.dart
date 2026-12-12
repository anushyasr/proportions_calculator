import 'package:intl/intl.dart';

/// A currency the user can pick.
class CurrencyInfo {
  const CurrencyInfo(this.code, this.name);
  final String code;
  final String name;

  /// Short symbol (`$`, `€`, `₹`, or the code when there is none).
  String get symbol =>
      NumberFormat.simpleCurrency(name: code, locale: 'en').currencySymbol;

  /// Standard fraction digits (USD 2, JPY 0, KWD 3).
  int get digits => NumberFormat.currency(name: code).decimalDigits ?? 2;
}

/// Region (ISO 3166) → currency (ISO 4217): what "Auto" resolves to.
const Map<String, String> _regionCurrency = {
  // Euro area
  'AT': 'EUR', 'BE': 'EUR', 'BG': 'EUR', 'CY': 'EUR', 'DE': 'EUR',
  'EE': 'EUR', 'ES': 'EUR', 'FI': 'EUR', 'FR': 'EUR', 'GR': 'EUR',
  'HR': 'EUR', 'IE': 'EUR', 'IT': 'EUR', 'LT': 'EUR', 'LU': 'EUR',
  'LV': 'EUR', 'MT': 'EUR', 'NL': 'EUR', 'PT': 'EUR', 'SI': 'EUR',
  'SK': 'EUR', 'AD': 'EUR', 'MC': 'EUR', 'SM': 'EUR', 'VA': 'EUR',
  'ME': 'EUR', 'XK': 'EUR',
  // Americas
  'US': 'USD', 'PR': 'USD', 'EC': 'USD', 'SV': 'USD', 'CA': 'CAD',
  'MX': 'MXN', 'BR': 'BRL', 'AR': 'ARS', 'CL': 'CLP', 'CO': 'COP',
  'PE': 'PEN', 'UY': 'UYU', 'BO': 'BOB', 'PY': 'PYG', 'CR': 'CRC',
  'GT': 'GTQ', 'DO': 'DOP', 'JM': 'JMD', 'TT': 'TTD', 'PA': 'PAB',
  // Europe (non-euro)
  'GB': 'GBP', 'CH': 'CHF', 'LI': 'CHF', 'SE': 'SEK', 'NO': 'NOK',
  'DK': 'DKK', 'IS': 'ISK', 'PL': 'PLN', 'CZ': 'CZK', 'HU': 'HUF',
  'RO': 'RON', 'RS': 'RSD', 'UA': 'UAH', 'RU': 'RUB', 'BY': 'BYN',
  'TR': 'TRY',
  // Asia & Pacific
  'JP': 'JPY', 'CN': 'CNY', 'HK': 'HKD', 'MO': 'MOP', 'TW': 'TWD',
  'KR': 'KRW', 'IN': 'INR', 'PK': 'PKR', 'BD': 'BDT', 'LK': 'LKR',
  'NP': 'NPR', 'TH': 'THB', 'VN': 'VND', 'ID': 'IDR', 'MY': 'MYR',
  'SG': 'SGD', 'PH': 'PHP', 'KH': 'KHR', 'MM': 'MMK', 'KZ': 'KZT',
  'UZ': 'UZS', 'GE': 'GEL', 'AM': 'AMD', 'AZ': 'AZN', 'MN': 'MNT',
  'AU': 'AUD', 'NZ': 'NZD', 'FJ': 'FJD', 'PG': 'PGK',
  // Middle East & Africa
  'AE': 'AED', 'SA': 'SAR', 'QA': 'QAR', 'KW': 'KWD', 'BH': 'BHD',
  'OM': 'OMR', 'JO': 'JOD', 'IL': 'ILS', 'LB': 'LBP', 'IQ': 'IQD',
  'IR': 'IRR', 'EG': 'EGP', 'MA': 'MAD', 'DZ': 'DZD', 'TN': 'TND',
  'LY': 'LYD', 'ZA': 'ZAR', 'NG': 'NGN', 'KE': 'KES', 'GH': 'GHS',
  'TZ': 'TZS', 'UG': 'UGX', 'ET': 'ETB',
};

const Map<String, String> _names = {
  'AED': 'United Arab Emirates Dirham',
  'AMD': 'Armenian Dram',
  'ARS': 'Argentine Peso',
  'AUD': 'Australian Dollar',
  'AZN': 'Azerbaijani Manat',
  'BDT': 'Bangladeshi Taka',
  'BHD': 'Bahraini Dinar',
  'BOB': 'Bolivian Boliviano',
  'BRL': 'Brazilian Real',
  'BYN': 'Belarusian Ruble',
  'CAD': 'Canadian Dollar',
  'CHF': 'Swiss Franc',
  'CLP': 'Chilean Peso',
  'CNY': 'Chinese Yuan',
  'COP': 'Colombian Peso',
  'CRC': 'Costa Rican Colón',
  'CZK': 'Czech Koruna',
  'DKK': 'Danish Krone',
  'DOP': 'Dominican Peso',
  'DZD': 'Algerian Dinar',
  'EGP': 'Egyptian Pound',
  'ETB': 'Ethiopian Birr',
  'EUR': 'Euro',
  'FJD': 'Fijian Dollar',
  'GBP': 'British Pound',
  'GEL': 'Georgian Lari',
  'GHS': 'Ghanaian Cedi',
  'GTQ': 'Guatemalan Quetzal',
  'HKD': 'Hong Kong Dollar',
  'HUF': 'Hungarian Forint',
  'IDR': 'Indonesian Rupiah',
  'ILS': 'Israeli New Shekel',
  'INR': 'Indian Rupee',
  'IQD': 'Iraqi Dinar',
  'IRR': 'Iranian Rial',
  'ISK': 'Icelandic Króna',
  'JMD': 'Jamaican Dollar',
  'JOD': 'Jordanian Dinar',
  'JPY': 'Japanese Yen',
  'KES': 'Kenyan Shilling',
  'KHR': 'Cambodian Riel',
  'KRW': 'South Korean Won',
  'KWD': 'Kuwaiti Dinar',
  'KZT': 'Kazakhstani Tenge',
  'LBP': 'Lebanese Pound',
  'LKR': 'Sri Lankan Rupee',
  'LYD': 'Libyan Dinar',
  'MAD': 'Moroccan Dirham',
  'MMK': 'Myanmar Kyat',
  'MNT': 'Mongolian Tögrög',
  'MOP': 'Macanese Pataca',
  'MXN': 'Mexican Peso',
  'MYR': 'Malaysian Ringgit',
  'NGN': 'Nigerian Naira',
  'NOK': 'Norwegian Krone',
  'NPR': 'Nepalese Rupee',
  'NZD': 'New Zealand Dollar',
  'OMR': 'Omani Rial',
  'PAB': 'Panamanian Balboa',
  'PEN': 'Peruvian Sol',
  'PGK': 'Papua New Guinean Kina',
  'PHP': 'Philippine Peso',
  'PKR': 'Pakistani Rupee',
  'PLN': 'Polish Zloty',
  'PYG': 'Paraguayan Guaraní',
  'QAR': 'Qatari Riyal',
  'RON': 'Romanian Leu',
  'RSD': 'Serbian Dinar',
  'RUB': 'Russian Ruble',
  'SAR': 'Saudi Riyal',
  'SEK': 'Swedish Krona',
  'SGD': 'Singapore Dollar',
  'THB': 'Thai Baht',
  'TND': 'Tunisian Dinar',
  'TRY': 'Turkish Lira',
  'TTD': 'Trinidad and Tobago Dollar',
  'TWD': 'New Taiwan Dollar',
  'TZS': 'Tanzanian Shilling',
  'UAH': 'Ukrainian Hryvnia',
  'UGX': 'Ugandan Shilling',
  'USD': 'US Dollar',
  'UYU': 'Uruguayan Peso',
  'UZS': 'Uzbekistani Som',
  'VND': 'Vietnamese Dong',
  'ZAR': 'South African Rand',
};

/// All selectable currencies, sorted by code. Includes every currency that
/// "Auto" can resolve to.
final List<CurrencyInfo> allCurrencies = (() {
  final codes = {..._regionCurrency.values}.toList()..sort();
  return [for (final c in codes) CurrencyInfo(c, _names[c] ?? c)];
})();

/// Looks up a currency by ISO code (case-insensitive); `null` if unknown.
CurrencyInfo? currencyByCode(String? code) {
  if (code == null) return null;
  final up = code.toUpperCase();
  for (final c in allCurrencies) {
    if (c.code == up) return c;
  }
  return null;
}

/// The region of a locale tag (`en-GB` → `GB`, `de` → `null`).
String? regionOfTag(String tag) {
  for (final part in tag.split(RegExp('[-_]')).skip(1)) {
    if (RegExp(r'^[A-Za-z]{2}$').hasMatch(part)) return part.toUpperCase();
  }
  return null;
}

/// The currency "Auto" picks for a device locale tag, or `null` when the tag
/// has no (known) region.
String? autoCurrencyFor(String deviceTag) {
  final region = regionOfTag(deviceTag);
  return region == null ? null : _regionCurrency[region];
}
