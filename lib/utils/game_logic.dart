import 'dart:math';
import '../models/lobby.dart';
import '../models/player.dart';

/// Helper class for game logic operations
class GameLogic {
  static final Random _random = Random();

  /// Generate all round setups for the game
  /// Each round assigns a different imposter and distributes words
  static List<RoundSetup> generateRoundSetups({
    required List<Player> players,
    required Map<String, String> submittedWords,
    required int totalRounds,
  }) {
    if (players.isEmpty) {
      throw Exception('No players to generate rounds for');
    }

    if (submittedWords.isEmpty) {
      throw Exception('No submitted words available');
    }

    final List<RoundSetup> roundSetups = [];
    final List<String> availableWords = submittedWords.values.toList();
    final List<String> usedImposters = [];

    for (int round = 1; round <= totalRounds; round++) {
      // Select imposter - try to avoid repeats if possible
      String imposterId;
      if (usedImposters.length >= players.length) {
        // All players have been imposter, start over
        usedImposters.clear();
      }
      
      final availablePlayers = players
          .where((p) => !usedImposters.contains(p.id))
          .toList();
      
      if (availablePlayers.isEmpty) {
        // Fallback: pick random player
        imposterId = players[_random.nextInt(players.length)].id;
      } else {
        imposterId = availablePlayers[_random.nextInt(availablePlayers.length)].id;
      }
      
      usedImposters.add(imposterId);

      // Select a random word for this round
      final roundWord = availableWords[_random.nextInt(availableWords.length)];

      // Create player word map
      final Map<String, String> playerWordMap = {};
      
      for (final player in players) {
        if (player.id == imposterId) {
          // Imposter gets no word or a blank word
          playerWordMap[player.id] = '';
        } else {
          // Non-imposters get the round word
          playerWordMap[player.id] = roundWord;
        }
      }

      roundSetups.add(RoundSetup(
        roundNumber: round,
        imposterId: imposterId,
        word: roundWord,
        playerWordMap: playerWordMap,
      ));
    }

    return roundSetups;
  }

  /// Get the word for a specific player in a specific round
  static String? getPlayerWordForRound({
    required List<RoundSetup> roundSetups,
    required int roundNumber,
    required String playerId,
  }) {
    try {
      final roundSetup = roundSetups.firstWhere(
        (setup) => setup.roundNumber == roundNumber,
      );
      return roundSetup.playerWordMap[playerId];
    } catch (e) {
      return null;
    }
  }

  /// Check if a player is the imposter in a specific round
  static bool isPlayerImposterInRound({
    required List<RoundSetup> roundSetups,
    required int roundNumber,
    required String playerId,
  }) {
    try {
      final roundSetup = roundSetups.firstWhere(
        (setup) => setup.roundNumber == roundNumber,
      );
      return roundSetup.imposterId == playerId;
    } catch (e) {
      return false;
    }
  }

  /// Get the imposter ID for a specific round
  static String? getImposterForRound({
    required List<RoundSetup> roundSetups,
    required int roundNumber,
  }) {
    try {
      final roundSetup = roundSetups.firstWhere(
        (setup) => setup.roundNumber == roundNumber,
      );
      return roundSetup.imposterId;
    } catch (e) {
      return null;
    }
  }

  /// Check if the voted player is the imposter
  static bool isVotedPlayerImposter({
    required List<RoundSetup> roundSetups,
    required int roundNumber,
    required String votedPlayerId,
  }) {
    final imposterId = getImposterForRound(
      roundSetups: roundSetups,
      roundNumber: roundNumber,
    );
    return imposterId == votedPlayerId;
  }

  /// Determine the most voted player from vote results
  static String? getMostVotedPlayer({
    required Map<String, String> votes, // voterId -> votedPlayerId
  }) {
    if (votes.isEmpty) return null;

    // Count votes for each player
    final Map<String, int> voteCount = {};
    for (final votedPlayerId in votes.values) {
      voteCount[votedPlayerId] = (voteCount[votedPlayerId] ?? 0) + 1;
    }

    // Find player with most votes
    String? mostVotedPlayer;
    int maxVotes = 0;
    
    voteCount.forEach((playerId, count) {
      if (count > maxVotes) {
        maxVotes = count;
        mostVotedPlayer = playerId;
      }
    });

    return mostVotedPlayer;
  }

  /// Get vote statistics
  static Map<String, int> getVoteStatistics({
    required Map<String, String> votes, // voterId -> votedPlayerId
  }) {
    final Map<String, int> voteCount = {};
    for (final votedPlayerId in votes.values) {
      voteCount[votedPlayerId] = (voteCount[votedPlayerId] ?? 0) + 1;
    }
    return voteCount;
  }

  /// Simulate AI player votes (for demo purposes)
  static Map<String, String> simulateAIVotes({
    required List<Player> players,
    required String currentPlayerId,
    required String? currentPlayerVote,
    required int roundNumber,
    required List<RoundSetup> roundSetups,
  }) {
    final Map<String, String> allVotes = {};
    
    // Add current player's vote if they voted
    if (currentPlayerVote != null) {
      allVotes[currentPlayerId] = currentPlayerVote;
    }

    // Get imposter for this round
    final imposterId = getImposterForRound(
      roundSetups: roundSetups,
      roundNumber: roundNumber,
    );

    // Simulate other players voting
    for (final player in players) {
      if (player.id == currentPlayerId) continue; // Skip current player
      
      // AI logic: slight bias to vote for imposter, but not guaranteed
      final otherPlayers = players.where((p) => p.id != player.id).toList();
      if (otherPlayers.isEmpty) continue;

      // 40% chance to vote for imposter if they know
      // 60% chance to vote randomly
      String votedPlayerId;
      if (imposterId != null && _random.nextDouble() < 0.4) {
        votedPlayerId = imposterId;
      } else {
        votedPlayerId = otherPlayers[_random.nextInt(otherPlayers.length)].id;
      }
      
      allVotes[player.id] = votedPlayerId;
    }

    return allVotes;
  }
}

