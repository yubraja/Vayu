class User {
  String email;

  String password;
  String first_name;
  String last_name;
  String? roles;
  
  User({
    required this.email,
     required this.first_name,
    required this.last_name,
    required this.password,
   
    this.roles,
  });

  static User fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'],
      first_name: json['first_name'],
      last_name: json['last_name'],
      password: json['password'],
    );
  }

  static Map<String, dynamic> toJson(User user) {
    return {
      'email': user.email,
      'first_name': user.first_name,
      'last_name': user.last_name,
      'password': user.password,
    };
  }
}
