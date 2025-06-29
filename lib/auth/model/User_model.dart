class UserModel {
  final String id;
  final String name;
  final String email;
  final String password; // Retained as per your request
  String userAvatar;
  List<String> following;
  final List<String> followers;
  String phoneNumber;
  String address;
  String dateOfBirth;
  String gender;
  String phoneCode;
  bool isSubscribed;
  bool isSubscribedWithCourses;
  String subscriptionId;
  String subscriptionType; // New field for subscription type (e.g., "months", "annual", etc.)
  List<String> booksPurchased;
  List<String> blockedUsers; // List of user IDs that this user has blocked
  String contentFilterLevel; // "low", "medium", "high" - determines the level of content filtering
  Map<String, dynamic> membershipAgreement; // Store membership agreement data
  bool isActive; // Track if user is currently active
  DateTime? lastActiveAt; // Track when user was last active

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password, // Retained as per your request
    this.userAvatar = 'https://via.placeholder.com/150',
    List<String>? following,
    this.followers = const [],
    this.phoneNumber = '',
    this.address = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.phoneCode = '',
    this.isSubscribed = false,
    this.isSubscribedWithCourses = false,
    this.subscriptionId = '',
    this.subscriptionType = '', // Default empty string
    List<String>? booksPurchased,
    List<String>? blockedUsers,
    this.contentFilterLevel = 'medium',
    Map<String, dynamic>? membershipAgreement,
    this.isActive = false,
    this.lastActiveAt,
  })  : following = following ?? [],
        booksPurchased = booksPurchased ?? [],
        blockedUsers = blockedUsers ?? [],
        membershipAgreement = membershipAgreement ?? {};

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password, // Retained as per your request
      'userAvatar': userAvatar,
      'following': following,
      'followers': followers,
      'phoneNumber': phoneNumber,
      'address': address,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'phoneCode': phoneCode,
      'isSubscribed': isSubscribed,
      'booksPurchased': booksPurchased,
      'isSubscribedWithCourses': isSubscribedWithCourses,
      "subscriptionId": subscriptionId,
      'subscriptionType': subscriptionType, // Added subscriptionType field
      'blockedUsers': blockedUsers,
      'contentFilterLevel': contentFilterLevel,
      'userAvatar': userAvatar,
      'membershipAgreement': membershipAgreement,
      'isActive': isActive,
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }

  // Create UserModel from Firestore data
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '', // Retained as per your request
      userAvatar: map['userAvatar'] ?? 'https://via.placeholder.com/150',
      following: List<String>.from(map['following'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      dateOfBirth: map['dateOfBirth'] ?? '',
      gender: map['gender'] ?? '',
      phoneCode: map['phoneCode'] ?? '',
      isSubscribed: map['isSubscribed'] ?? false,
      isSubscribedWithCourses: map['isSubscribedWithCourses'] ?? false,
      subscriptionId: map['subscriptionId'] ?? '',
      subscriptionType: map['subscriptionType'] ?? '',
      booksPurchased: List<String>.from(map['booksPurchased'] ?? []),
      blockedUsers: List<String>.from(map['blockedUsers'] ?? []),
      contentFilterLevel: map['contentFilterLevel'] ?? 'medium',
      membershipAgreement: Map<String, dynamic>.from(map['membershipAgreement'] ?? {}),
      isActive: map['isActive'] ?? false,
      lastActiveAt: map['lastActiveAt'] != null ? DateTime.parse(map['lastActiveAt']) : null,
    );
  }

  // Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? password, // Retained as per your request
    String? userAvatar,
    List<String>? following,
    List<String>? followers,
    String? phoneNumber,
    String? address,
    String? dateOfBirth,
    String? gender,
    String? phoneCode,
    bool? isSubscribed,
    bool? isSubscribedWithCourses,
    String? SubscriptionId,
    String? subscriptionType,
    List<String>? booksPurchased,
    List<String>? blockedUsers,
    String? contentFilterLevel,
    Map<String, dynamic>? membershipAgreement,
    bool? isActive,
    DateTime? lastActiveAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password, // Retained as per your request
      userAvatar: userAvatar ?? this.userAvatar,
      following: following ?? this.following,
      followers: followers ?? this.followers,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phoneCode: phoneCode ?? this.phoneCode,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      isSubscribedWithCourses:
          isSubscribedWithCourses ?? this.isSubscribedWithCourses,
      subscriptionId: SubscriptionId ?? subscriptionId,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      booksPurchased: booksPurchased ?? this.booksPurchased,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      contentFilterLevel: contentFilterLevel ?? this.contentFilterLevel,
      membershipAgreement: membershipAgreement ?? this.membershipAgreement,
      isActive: isActive ?? this.isActive,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
