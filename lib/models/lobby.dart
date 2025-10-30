import 'player.dart';

/// Lobby model representing a multiplayer game lobby
class Lobby {
  /// Unique identifier for the lobby
  final String id;
  
  /// Human-readable invite code for joining the lobby
  final String inviteCode;
  
  /// Display name/title of the lobby
  final String name;
  
  /// Maximum number of players allowed in the lobby
  final int maxPlayers;
  
  /// Minimum number of players required to start the game
  final int minPlayers;
  
  /// List of players currently in the lobby
  final List<Player> players;

  // List of words submitted by players
  final Map<String, String> submittedWords;

  // List of round setups
  final List<RoundSetup> roundSetups;
  
  /// Whether the game has started
  final bool isGameStarted;
  
  /// Current lobby status
  final LobbyStatus status;
  
  /// Timestamp when the lobby was created
  final DateTime createdAt;

  const Lobby({
    required this.id,
    required this.inviteCode,
    required this.name,
    this.maxPlayers = 6,
    this.minPlayers = 4,
    this.players = const [],
    this.isGameStarted = false,
    this.status = LobbyStatus.waiting,
    required this.createdAt,
    this.submittedWords = const {},
    this.roundSetups = const [],
  });

  /// Gets the current number of players in the lobby
  int get currentPlayerCount => players.length;

  /// Checks if the lobby is full
  bool get isFull => currentPlayerCount >= maxPlayers;

  /// Checks if the lobby has enough players to start
  bool get canStartGame => currentPlayerCount >= minPlayers && !isGameStarted;

  /// Checks if all players are ready
  bool get allPlayersReady => players.isNotEmpty && players.every((player) => player.isReady);

  /// Gets the lobby host (first player who is marked as host)
  Player? get host => players.cast<Player?>().firstWhere(
    (player) => player?.isHost == true,
    orElse: () => null,
  );

  /// Gets the number of ready players
  int get readyPlayerCount => players.where((player) => player.isReady).length;

  /// Creates a copy of this lobby with updated properties
  Lobby copyWith({
    String? id,
    String? inviteCode,
    String? name,
    int? maxPlayers,
    int? minPlayers,
    List<Player>? players,
    bool? isGameStarted,
    LobbyStatus? status,
    DateTime? createdAt,
    Map<String, String>? submittedWords,
    List<RoundSetup>? roundSetups,
  }) {
    return Lobby(
      id: id ?? this.id,
      inviteCode: inviteCode ?? this.inviteCode,
      name: name ?? this.name,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      minPlayers: minPlayers ?? this.minPlayers,
      players: players ?? this.players,
      isGameStarted: isGameStarted ?? this.isGameStarted,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      submittedWords: submittedWords ?? this.submittedWords,
      roundSetups: roundSetups ?? this.roundSetups,
    );
  }

  /// Adds a player to the lobby
  Lobby addPlayer(Player player) {
    if (isFull) {
      throw Exception('Lobby is full');
    }
    
    // Make the first player the host if no host exists
    final updatedPlayer = host == null ? player.copyWith(isHost: true) : player;
    final updatedPlayers = [...players, updatedPlayer];
    
    return copyWith(players: updatedPlayers);
  }

  /// Removes a player from the lobby
  Lobby removePlayer(String playerId) {
    final updatedPlayers = players.where((player) => player.id != playerId).toList();
    
    // If the host left, make the next player the host
    if (updatedPlayers.isNotEmpty && !updatedPlayers.any((player) => player.isHost)) {
      updatedPlayers[0] = updatedPlayers[0].copyWith(isHost: true);
    }
    
    return copyWith(players: updatedPlayers);
  }

  /// Updates a player's ready status
  Lobby updatePlayerReady(String playerId, bool isReady) {
    final updatedPlayers = players.map((player) {
      return player.id == playerId ? player.copyWith(isReady: isReady) : player;
    }).toList();
    
    return copyWith(players: updatedPlayers);
  }

  /// Converts the lobby to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inviteCode': inviteCode,
      'name': name,
      'maxPlayers': maxPlayers,
      'minPlayers': minPlayers,
      'players': players.map((player) => player.toJson()).toList(),
      'isGameStarted': isGameStarted,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'submittedWords': submittedWords,
      'roundSetups': roundSetups.map((roundSetup) => roundSetup.toJson()).toList(),
    };
  }

  /// Creates a lobby from a JSON map
  factory Lobby.fromJson(Map<String, dynamic> json) {
    return Lobby(
      id: json['id'] as String,
      inviteCode: json['inviteCode'] as String,
      name: json['name'] as String,
      maxPlayers: json['maxPlayers'] as int? ?? 6,
      minPlayers: json['minPlayers'] as int? ?? 4,
      players: (json['players'] as List<dynamic>?)
          ?.map((playerJson) => Player.fromJson(playerJson as Map<String, dynamic>))
          .toList() ?? [],
      isGameStarted: json['isGameStarted'] as bool? ?? false,
      status: LobbyStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => LobbyStatus.waiting,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      submittedWords: (json['submittedWords'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as String)) ?? {},
      roundSetups: (json['roundSetups'] as List<dynamic>?)?.map((r) => RoundSetup.fromJson(r as Map<String, dynamic>)).toList() ?? [],
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lobby && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Lobby(id: $id, inviteCode: $inviteCode, players: ${currentPlayerCount}/$maxPlayers, status: $status, submittedWords: $submittedWords, roundSetups: $roundSetups)';
  }
}

/// Enum representing different lobby status states
enum LobbyStatus {
  /// Lobby is waiting for players
  waiting,
  
  /// Lobby is ready to start (enough players)
  ready,
  
  /// Game is starting
  starting,
  
  /// Game is in progress
  inProgress,
  
  /// Game has ended
  finished,
  
  /// Lobby has been closed
  closed,
}

/// Extension on LobbyStatus for display purposes
extension LobbyStatusExtension on LobbyStatus {
  /// Human-readable display name for the status
  String get displayName {
    switch (this) {
      case LobbyStatus.waiting:
        return 'Waiting for Players';
      case LobbyStatus.ready:
        return 'Ready to Start';
      case LobbyStatus.starting:
        return 'Starting Game';
      case LobbyStatus.inProgress:
        return 'Game in Progress';
      case LobbyStatus.finished:
        return 'Game Finished';
      case LobbyStatus.closed:
        return 'Lobby Closed';
    }
  }

  /// Color hex code associated with the status
  String get colorHex {
    switch (this) {
      case LobbyStatus.waiting:
        return '#F59E0B'; // Amber
      case LobbyStatus.ready:
        return '#10B981'; // Green
      case LobbyStatus.starting:
        return '#8B5CF6'; // Purple
      case LobbyStatus.inProgress:
        return '#3B82F6'; // Blue
      case LobbyStatus.finished:
        return '#6B7280'; // Gray
      case LobbyStatus.closed:
        return '#EF4444'; // Red
    }
  }
}

/// Data for a round: Imposter, word, and mapping of playerId to the word they see
class RoundSetup {
  /// Round number
  final int roundNumber;

  /// Imposter ID
  final String imposterId;

  /// Word for the round
  final String word;

  /// Map of playerId -> word (if imposter, could be empty or a fake word)
  final Map<String, String> playerWordMap;

  const RoundSetup({
    required this.roundNumber,
    required this.imposterId,
    required this.word,
    required this.playerWordMap,
  });

  Map<String, dynamic> toJson() => {
    'roundNumber': roundNumber,
    'imposterId': imposterId,
    'word': word,
    'playerWordMap': playerWordMap,
  };

  factory RoundSetup.fromJson(Map<String, dynamic> json) => RoundSetup(
    roundNumber: json['roundNumber'] as int,
    imposterId: json['imposterId'] as String,
    word: json['word'] as String,
    playerWordMap: Map<String,String>.from(json['playerWordMap'] as Map),
  );
}