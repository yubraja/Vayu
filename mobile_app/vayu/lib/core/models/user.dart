class User {
  int? id;
  String email;
  String password;
  String firstName;
  String lastName;
  String? profilePicture;
  bool isVerified;
  String? deviceId;

  User({
    this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.password,
    this.profilePicture,
    required this.isVerified,
    this.deviceId
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
      profilePicture: json['profilePicture'],
      isVerified: json['isVerified'],
      deviceId: json['deviceId']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'password': password,
      'profilePicture': profilePicture,
      'isVerified': isVerified,
      'deviceId':deviceId
    };
  }
}
