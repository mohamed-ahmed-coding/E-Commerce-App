class UserModel {
  final String? uid;
  final String? name;
  final String? email;
  final String? password;
  final String? image;
  final String? phone;
  final DateTime? createdAt;

  UserModel({
    this.uid,
    this.name,
    this.email,
    this.password,
    this.image,
    this.phone,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    return UserModel(
      uid: map['id'] ?? map['uid'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      image: map['image'],
      phone: map['phone'],
      createdAt: rawCreatedAt == null
          ? null
          : (rawCreatedAt is DateTime ? rawCreatedAt : rawCreatedAt.toDate()),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': uid,
      'name': name,
      'email': email,
      'password': password,
      'image': image,
      'phone': phone,
      'createdAt': createdAt,
    };
  }
}
