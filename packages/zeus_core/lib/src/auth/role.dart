/// Mirrors `Role` in openapi.yaml.
enum Role {
  client,
  partner,
  admin;

  static Role? tryParse(String? value) {
    for (final role in values) {
      if (role.name == value) return role;
    }
    return null;
  }
}
