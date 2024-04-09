class User {
  String email;

  String password;
  String firstName;
  String lastName;
  String? roles;
  
  User({
    required this.email,
     required this.firstName,
    required this.lastName,
    required this.password,
   
    this.roles,
  });

  static User fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
    );
  }

  static Map<String, dynamic> toJson(User user) {
    return {
      'email': user.email,
      'firstName': user.firstName,
      'lastName': user.lastName,
      'password': user.password,
    };
  }
}
