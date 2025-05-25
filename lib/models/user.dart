class UserModel {
  String name;
  String email;
  String nic;
  String address;
  String contactNumber;
  String district;
  String province;
  String dob;

  UserModel({
    required this.name,
    required this.email,
    required this.nic,
    required this.address,
    required this.contactNumber,
    required this.district,
    required this.province,
    required this.dob,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      nic: map['nic'] ?? '',
      address: map['address'] ?? '',
      contactNumber: map['contact_number'] ?? '',
      district: map['district'] ?? '',
      province: map['province'] ?? '',
      dob: map['dob']?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'nic': nic,
      'address': address,
      'contact_number': contactNumber,
      'district': district,
      'province': province,
      'dob':dob,
    };
  }
}
