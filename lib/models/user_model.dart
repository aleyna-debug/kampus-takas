class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String university;
  final String department;
  final double rating;
  final int completedSwaps;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.university,
    this.department = '',
    this.rating = 5.0,
    this.completedSwaps = 0,
  });

  // Firestore'a veri gönderirken Map formatına çevirir
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'university': university,
      'department': department,
      'rating': rating,
      'completedSwaps': completedSwaps,
    };
  }

  // Firestore'dan gelen veriyi Dart nesnesine çevirir
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      university: map['university'] ?? '',
      department: map['department'] ?? '',
      rating: (map['rating'] ?? 5.0).toDouble(),
      completedSwaps: map['completedSwaps'] ?? 0,
    );
  }
}
