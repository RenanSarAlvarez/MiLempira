class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String currency;
  final bool onboardingCompleted;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.currency,
    required this.onboardingCompleted,
  });

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      uid: data['uid'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      currency: data['currency'] as String,
      onboardingCompleted: data['onboardingCompleted'] as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'currency': currency,
      'onboardingCompleted': onboardingCompleted,
    };
  }

  String get firstName {
    return name.trim().split(RegExp(r'\s+')).first;
  }
}
