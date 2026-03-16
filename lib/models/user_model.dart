class UserModel {
  final String id;
  final String username;
  final String email;
  final int chips;
  final String? avatarUrl;
  final int gamesPlayed;
  final int gamesWon;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.chips,
    this.avatarUrl,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      chips: json['chips'] ?? 0,
      avatarUrl: json['avatarUrl'],
      gamesPlayed: json['gamesPlayed'] ?? 0,
      gamesWon: json['gamesWon'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'chips': chips,
        'avatarUrl': avatarUrl,
        'gamesPlayed': gamesPlayed,
        'gamesWon': gamesWon,
        'createdAt': createdAt.toIso8601String(),
      };

  UserModel copyWith({int? chips}) {
    return UserModel(
      id: id,
      username: username,
      email: email,
      chips: chips ?? this.chips,
      avatarUrl: avatarUrl,
      gamesPlayed: gamesPlayed,
      gamesWon: gamesWon,
      createdAt: createdAt,
    );
  }
}
