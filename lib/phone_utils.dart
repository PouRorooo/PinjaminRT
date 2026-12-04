/// Domain email internal untuk Firebase Authentication.
/// 628xxxxxxxxxx@pinjamrt.app
const String kAuthEmailDomain = 'pinjamrt.app';

/// Menyeragamkan nomor WA Indonesia menjadi format 62xxxxxxxxxx.
/// Contoh:
/// - 081234567890  -> 6281234567890
/// - +62 812-3456-7890 -> 6281234567890
/// - 81234567890   -> 6281234567890
String normalizePhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('0')) {
    digits = '62${digits.substring(1)}';
  } else if (digits.startsWith('8')) {
    digits = '62$digits';
  }
  return digits;
}

String phoneToAuthEmail(String phone) {
  return '${normalizePhone(phone)}@$kAuthEmailDomain';
}
