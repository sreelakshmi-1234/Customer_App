// Map ISO country code to phone dial code
String? getPhoneDialCodeFromISOCode(String isoCode) {
  final Map<String, String> countryCodeMap = {
    'IN': '91', // India
    'US': '1', // United States
    'CA': '1', // Canada
    'GB': '44', // United Kingdom
    'AU': '61', // Australia
    'DE': '49', // Germany
    'FR': '33', // France
    'IT': '39', // Italy
    'ES': '34', // Spain
    'BR': '55', // Brazil
    'MX': '52', // Mexico
    'JP': '81', // Japan
    'CN': '86', // China
    'KR': '82', // South Korea
    'RU': '7', // Russia
    'AE': '971', // UAE
    'SA': '966', // Saudi Arabia
    'PK': '92', // Pakistan
    'BD': '880', // Bangladesh
    'NG': '234', // Nigeria
    'ZA': '27', // South Africa
    'EG': '20', // Egypt
    'TR': '90', // Turkey
    'ID': '62', // Indonesia
    'PH': '63', // Philippines
    'TH': '66', // Thailand
    'VN': '84', // Vietnam
    'MY': '60', // Malaysia
    'SG': '65', // Singapore
    'NZ': '64', // New Zealand
    'IE': '353', // Ireland
    'NL': '31', // Netherlands
    'BE': '32', // Belgium
    'CH': '41', // Switzerland
    'AT': '43', // Austria
    'SE': '46', // Sweden
    'NO': '47', // Norway
    'DK': '45', // Denmark
    'FI': '358', // Finland
    'PL': '48', // Poland
    'PT': '351', // Portugal
    'GR': '30', // Greece
    'IL': '972', // Israel
    'AR': '54', // Argentina
    'CL': '56', // Chile
    'CO': '57', // Colombia
    'PE': '51', // Peru
    'VE': '58', // Venezuela
  };
  return countryCodeMap[isoCode.toUpperCase()];
}

// List of common country codes
final List<Map<String, String>> _countryCodes = [
  {'code': '+91', 'name': 'India (IN)'},
  {'code': '+1', 'name': 'USA/Canada'},
  {'code': '+44', 'name': 'UK'},
  {'code': '+971', 'name': 'UAE'},
  {'code': '+966', 'name': 'Saudi Arabia'},
  {'code': '+92', 'name': 'Pakistan'},
  {'code': '+880', 'name': 'Bangladesh'},
  {'code': '+61', 'name': 'Australia'},
  {'code': '+86', 'name': 'China'},
  {'code': '+81', 'name': 'Japan'},
  {'code': '+82', 'name': 'South Korea'},
  {'code': '+65', 'name': 'Singapore'},
  {'code': '+60', 'name': 'Malaysia'},
  {'code': '+66', 'name': 'Thailand'},
  {'code': '+84', 'name': 'Vietnam'},
  {'code': '+62', 'name': 'Indonesia'},
  {'code': '+63', 'name': 'Philippines'},
  {'code': '+49', 'name': 'Germany'},
  {'code': '+33', 'name': 'France'},
  {'code': '+39', 'name': 'Italy'},
  {'code': '+34', 'name': 'Spain'},
  {'code': '+7', 'name': 'Russia'},
  {'code': '+27', 'name': 'South Africa'},
  {'code': '+20', 'name': 'Egypt'},
  {'code': '+90', 'name': 'Turkey'},
  {'code': '+55', 'name': 'Brazil'},
  {'code': '+52', 'name': 'Mexico'},
  {'code': '+234', 'name': 'Nigeria'},
  {'code': '+353', 'name': 'Ireland'},
  {'code': '+31', 'name': 'Netherlands'},
  {'code': '+32', 'name': 'Belgium'},
  {'code': '+41', 'name': 'Switzerland'},
  {'code': '+43', 'name': 'Austria'},
  {'code': '+46', 'name': 'Sweden'},
  {'code': '+47', 'name': 'Norway'},
  {'code': '+45', 'name': 'Denmark'},
  {'code': '+358', 'name': 'Finland'},
  {'code': '+48', 'name': 'Poland'},
  {'code': '+351', 'name': 'Portugal'},
  {'code': '+30', 'name': 'Greece'},
  {'code': '+972', 'name': 'Israel'},
  {'code': '+54', 'name': 'Argentina'},
  {'code': '+56', 'name': 'Chile'},
  {'code': '+57', 'name': 'Colombia'},
  {'code': '+51', 'name': 'Peru'},
  {'code': '+58', 'name': 'Venezuela'},
  {'code': '+64', 'name': 'New Zealand'},
];

String getPhoneNumberWithoutCountryCode(String phoneNumber) {
  if (phoneNumber.isEmpty) return '';

  // Try to remove any country code from the list (longest first)
  final sortedCodes = List<Map<String, String>>.from(_countryCodes)
    ..sort((a, b) => b['code']!.length.compareTo(a['code']!.length));

  for (var country in sortedCodes) {
    final code = country['code']!;
    if (phoneNumber.startsWith(code)) {
      return phoneNumber.substring(code.length).trim();
    }
  }

  // Remove any leading + and try to extract
  String cleaned = phoneNumber.trim();
  if (cleaned.startsWith('+')) {
    cleaned = cleaned.substring(1);
  }

  // Try to match and remove country codes (1-4 digits)
  for (int len = 4; len >= 1; len--) {
    if (cleaned.length > len) {
      final potentialCode = '+${cleaned.substring(0, len)}';
      for (var country in _countryCodes) {
        if (country['code'] == potentialCode) {
          return cleaned.substring(len).trim();
        }
      }
    }
  }

  // If no match, return as is (assuming it's already without country code)
  return cleaned;
}
