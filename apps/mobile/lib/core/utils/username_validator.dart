String normalizeUsername(String value) {
  final trimmed = value.trim().toLowerCase();
  return trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;
}

String? validateUsername(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Choose a username';
  }

  final username = normalizeUsername(value);

  if (username.length < 3 || username.length > 30) {
    return 'Username must be 3-30 characters';
  }

  if (username.contains('..')) {
    return 'Username cannot contain consecutive periods';
  }

  final valid = RegExp(r'^[a-z0-9](?:[a-z0-9._]*[a-z0-9])?$');
  if (!valid.hasMatch(username)) {
    return 'Use letters, numbers, periods, or underscores';
  }

  return null;
}
