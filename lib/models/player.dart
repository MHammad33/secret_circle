/// Player model representing a game participant in the lobby
class Player {
  /// Unique identifier for the player
  final String id;
  
  /// Display name of the player
  final String name;
  
  /// URL or asset path for the player's avatar image
  final String avatarUrl;
  
  /// Whether the player is ready to start the game
  final bool isReady;
  
  /// Whether this player is the lobby host
  final bool isHost;
  
  /// Player's current status (online, away, etc.)
  final PlayerStatus status;

  const Player({
    required this.id,
    required this.name,
    required this.avatarUrl,
    this.isReady = false,
    this.isHost = false,
    this.status = PlayerStatus.online,
  });

  /// Creates a copy of this player with updated properties
  Player copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    bool? isReady,
    bool? isHost,
    PlayerStatus? status,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isReady: isReady ?? this.isReady,
      isHost: isHost ?? this.isHost,
      status: status ?? this.status,
    );
  }

  /// Converts the player to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'isReady': isReady,
      'isHost': isHost,
      'status': status.name,
      'submittedWords': submittedWords,
      'roundSetups': roundSetups.map((roundSetup) => roundSetup.toJson()).toList(),
    };
  }

  /// Creates a player from a JSON map
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String,
      isReady: json['isReady'] as bool? ?? false,
      isHost: json['isHost'] as bool? ?? false,
      status: PlayerStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => PlayerStatus.online,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Player(id: $id, name: $name, isReady: $isReady, isHost: $isHost, status: $status)';
  }
}

/// Enum representing different player status states
enum PlayerStatus {
  /// Player is online and active
  online,
  
  /// Player is away from keyboard
  away,
  
  /// Player is offline
  offline,
  
  /// Player is in another game
  inGame,
}

/// Extension on PlayerStatus for display purposes
extension PlayerStatusExtension on PlayerStatus {
  /// Human-readable display name for the status
  String get displayName {
    switch (this) {
      case PlayerStatus.online:
        return 'Online';
      case PlayerStatus.away:
        return 'Away';
      case PlayerStatus.offline:
        return 'Offline';
      case PlayerStatus.inGame:
        return 'In Game';
    }
  }

  /// Color associated with the status for UI display
  String get colorHex {
    switch (this) {
      case PlayerStatus.online:
        return '#10B981'; // Green
      case PlayerStatus.away:
        return '#F59E0B'; // Amber
      case PlayerStatus.offline:
        return '#6B7280'; // Gray
      case PlayerStatus.inGame:
        return '#8B5CF6'; // Purple
    }
  }
}
