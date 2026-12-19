/// Mirrors `Role` in openapi.yaml.
enum Role {
  client,
  partner,
  admin,

  /// Admin web only, the finance section.
  accountant;

  static Role? tryParse(String? value) {
    for (final role in values) {
      if (role.name == value) return role;
    }
    return null;
  }
}
