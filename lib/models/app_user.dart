/// Represents a Califnco customer account.
///
/// In Phase A this model is populated by [MockAuthService].
/// In Phase B it can be mapped directly from Firebase Auth + Cloud Firestore.
class AppUser {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final DateTime createdAt;

  /// Returns 1–2 uppercase initials for the circular profile avatar.
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
