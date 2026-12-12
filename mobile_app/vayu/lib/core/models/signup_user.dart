class SignUpUser {
  String email;

  String password;
  String firstName;
  String lastName;

  SignUpUser({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.password,
  });

  static SignUpUser fromJson(Map<String, dynamic> json) {
    return SignUpUser(
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      password: json['password'],
     
    );
  }

  static Map<String, dynamic> toJson(SignUpUser user) {
    return {
      'email': user.email,
      'firstName': user.firstName,
      'lastName': user.lastName,
      'password': user.password,
      
    };
  }
}
