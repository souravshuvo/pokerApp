enum CardSuit { hearts, diamonds, clubs, spades }
enum CardValue { two, three, four, five, six, seven, eight, nine, ten, jack, queen, king, ace }
enum PlayerAction { fold, check, call, raise, allIn }
enum GamePhase { waiting, preFlop, flop, turn, river, showdown }
enum PlayerStatus { active, folded, allIn, sitting, waiting }

class PlayingCard {
  final CardSuit suit;
  final CardValue value;
  final bool faceUp;

  PlayingCard({required this.suit, required this.value, this.faceUp = true});

  factory PlayingCard.fromJson(Map<String, dynamic> json) {
    return PlayingCard(
      suit: CardSuit.values.firstWhere((s) => s.name == json['suit']),
      value: CardValue.values.firstWhere((v) => v.name == json['value']),
      faceUp: json['faceUp'] ?? true,
    );
  }

  String get displayValue {
    switch (value) {
      case CardValue.two: return '2';
      case CardValue.three: return '3';
      case CardValue.four: return '4';
      case CardValue.five: return '5';
      case CardValue.six: return '6';
      case CardValue.seven: return '7';
      case CardValue.eight: return '8';
      case CardValue.nine: return '9';
      case CardValue.ten: return '10';
      case CardValue.jack: return 'J';
      case CardValue.queen: return 'Q';
      case CardValue.king: return 'K';
      case CardValue.ace: return 'A';
    }
  }

  String get suitSymbol {
    switch (suit) {
      case CardSuit.hearts: return '♥';
      case CardSuit.diamonds: return '♦';
      case CardSuit.clubs: return '♣';
      case CardSuit.spades: return '♠';
    }
  }

  bool get isRed => suit == CardSuit.hearts || suit == CardSuit.diamonds;
}

class PlayerModel {
  final String id;
  final String username;
  final int chips;
  final int currentBet;
  final List<PlayingCard> cards;
  final PlayerStatus status;
  final int seatIndex;
  final bool isCurrentTurn;
  final String? handRank;

  PlayerModel({
    required this.id,
    required this.username,
    required this.chips,
    this.currentBet = 0,
    this.cards = const [],
    this.status = PlayerStatus.active,
    required this.seatIndex,
    this.isCurrentTurn = false,
    this.handRank,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      chips: json['chips'] ?? 0,
      currentBet: json['currentBet'] ?? 0,
      cards: (json['cards'] as List<dynamic>?)
              ?.map((c) => PlayingCard.fromJson(c))
              .toList() ??
          [],
      status: PlayerStatus.values.firstWhere(
        (s) => s.name == (json['status'] ?? 'active'),
        orElse: () => PlayerStatus.active,
      ),
      seatIndex: json['seatIndex'] ?? 0,
      isCurrentTurn: json['isCurrentTurn'] ?? false,
      handRank: json['handRank'],
    );
  }
}

class GameTable {
  final String id;
  final String name;
  final int smallBlind;
  final int bigBlind;
  final int maxPlayers;
  final int currentPlayers;
  final int minBuyIn;
  final int maxBuyIn;
  final List<PlayerModel> players;
  final List<PlayingCard> communityCards;
  final int pot;
  final GamePhase phase;
  final int? currentPlayerTurn;
  final int? dealerIndex;
  final int timeLeft;

  GameTable({
    required this.id,
    required this.name,
    required this.smallBlind,
    required this.bigBlind,
    required this.maxPlayers,
    required this.currentPlayers,
    required this.minBuyIn,
    required this.maxBuyIn,
    this.players = const [],
    this.communityCards = const [],
    this.pot = 0,
    this.phase = GamePhase.waiting,
    this.currentPlayerTurn,
    this.dealerIndex,
    this.timeLeft = 30,
  });

  factory GameTable.fromJson(Map<String, dynamic> json) {
    return GameTable(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      smallBlind: json['smallBlind'] ?? 10,
      bigBlind: json['bigBlind'] ?? 20,
      maxPlayers: json['maxPlayers'] ?? 6,
      currentPlayers: json['currentPlayers'] ?? 0,
      minBuyIn: json['minBuyIn'] ?? 100,
      maxBuyIn: json['maxBuyIn'] ?? 10000,
      players: (json['players'] as List<dynamic>?)
              ?.map((p) => PlayerModel.fromJson(p))
              .toList() ??
          [],
      communityCards: (json['communityCards'] as List<dynamic>?)
              ?.map((c) => PlayingCard.fromJson(c))
              .toList() ??
          [],
      pot: json['pot'] ?? 0,
      phase: GamePhase.values.firstWhere(
        (p) => p.name == (json['phase'] ?? 'waiting'),
        orElse: () => GamePhase.waiting,
      ),
      currentPlayerTurn: json['currentPlayerTurn'],
      dealerIndex: json['dealerIndex'],
      timeLeft: json['timeLeft'] ?? 30,
    );
  }
}

class Transaction {
  final String id;
  final String type; // 'purchase', 'win', 'loss', 'bet'
  final int amount;
  final String description;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id'] ?? json['id'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] ?? 0,
      description: json['description'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
