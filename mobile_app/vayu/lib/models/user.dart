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

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
      profilePicture: json['profilePicture'],
      isVerified: json['isVerified'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'password': password,
      'profilePicture': profilePicture,
      'isVerified': isVerified,
    };
  }
}
