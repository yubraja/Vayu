class User {
  String email;

  String password;
  String firstName;
  String lastName;
  String? profilePicture;
  bool isVerified;

  User({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.password,
    this.profilePicture,
    required this.isVerified,
  });

  static User fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
      profilePicture: json['profilePicture'],
      isVerified: json['isVerified'],
    );
  }

  static Map<String, dynamic> toJson(User user) {
    return {
      'email': user.email,
      'firstName': user.firstName,
      'lastName': user.lastName,
      'password': user.password,
      'profilePicture': user.profilePicture,
      'isVerified': user.isVerified
    };
  }


  
}
