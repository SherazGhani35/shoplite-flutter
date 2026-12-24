/// Formats cents as a price: 129999 -> "$1,299.99".
String formatCents(int cents) {
  final dollars = (cents ~/ 100).toString().replaceAllMapped(
    // A digit followed by groups of three digits gets a comma.
    RegExp(r'\d(?=(\d{3})+$)'),
    (match) => '${match[0]},',
  );
  final rest = (cents % 100).toString().padLeft(2, '0');
  return '\$$dollars.$rest';
}
