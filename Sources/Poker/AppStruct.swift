import SwiftUI

enum AppScene {
    case menu
    case game
    case gameSettings
    case settings
    case stats
    case blackJack
}

struct AppView: View {
    @State private var currentScene: AppScene = .menu

    @State private var aiCount: Int = 1
    @State private var difficulty: Int = 1
    @State private var blindIncrease: Bool = true
    @State private var cards: [Int] = Array(1...52).shuffled()
    @State private var flop:  [Int] = []
    @State private var turn:  [Int] = []
    @State private var river: [Int] = []
    @State private var playerCards: [[Int]] = []
    @State private var playerChips: [Int] = [500, 500, 500, 500, 500, 500]
    @State private var currentState: Int = 0
    @State private var dealerCards: [Int] = []
    @State private var playerState: Int = 0
    @State private var dealerState: Int = 0
    @State private var dealerTurn: Bool = false
    @State private var betted: Bool = false
    @State private var money: Int = 500
    @State private var bestHands: [[Int]] = [[0], [0], [0], [0], [0], [0]]
    @State private var bigBlind: Int = 0

    var body: some View {
        switch currentScene {
        case .menu:
            MenuView(
                onStartGame: {
                    currentScene = .gameSettings
                }, 
                onSettings: {
                    currentScene = .settings
                },
                onStats: {
                    currentScene = .stats
                },
                onBlackJack: {
                    cards = Array(1...52).shuffled()
                    playerCards = [[]]
                    dealerCards = []
                    blackJackDeal(cards: &cards, playerCards: &playerCards, dealerCards: &dealerCards)
                    currentScene = .blackJack
                },
            )

        case .gameSettings:
            GameSettingsView(
                onBack: {
                    currentScene = .menu
                },
                onStartGame: {
                    cards = Array(1...52).shuffled()
                    flop  = []
                    turn  = []
                    river = []
                    playerCards = []
                    currentState = 0
                    resetCards(cards: &cards, flop: &flop, turn: &turn, river: &river)
                    dealCards(cards: &cards, playerCards: &playerCards, aiCount: aiCount)
                    bigBlind = Int.random(in: 0 ..< aiCount)
                    bestHands = checkHand(cards: playerCards, community: [])
                    currentScene = .game
                },
                aiCount: $aiCount, 
                difficulty: $difficulty, 
                blindIncrease: $blindIncrease,
            )

        case .game:
            GameView(
                onBack: {
                    currentScene = .gameSettings
                },
                aiCount: $aiCount, 
                difficulty: $difficulty, 
                blindIncrease: $blindIncrease,
                cards: $cards,
                flop: $flop,
                turn: $turn,
                river: $river,
                playerCards: $playerCards,
                playerChips: $playerChips,
                currentState: $currentState,
                bestHands: $bestHands,
                bigBlind: $bigBlind
            )

        case .settings:
            SettingsView(
                onBack: {
                    currentScene = .menu
                }
            )

        case .stats:
            StatsView(
                onBack: {
                    currentScene = .menu
                }
            )

        case .blackJack:
            BlackJackView(
                onBack: {
                    playerCards = [[]]
                    dealerCards = []
                    playerState = 0
                    dealerState = 0
                    betted = false
                    currentScene = .menu
                },
                cards: $cards,
                playerCards: $playerCards,
                dealerCards: $dealerCards,
                playerState: $playerState,
                dealerState: $dealerState,
                dealerTurn: $dealerTurn,
                betted: $betted,
                money: $money
            )
        }
    }
}