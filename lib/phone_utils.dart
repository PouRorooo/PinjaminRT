/// Domain email internal untuk Firebase Authentication.
/// 628xxxxxxxxxx@pinjamrt.app
const String kAuthEmailDomain = 'pinjamrt.app';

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
