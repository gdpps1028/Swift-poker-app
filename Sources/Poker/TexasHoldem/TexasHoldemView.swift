import SwiftUI


struct GameView: View {

    var onBack: () -> Void = {}

    @Binding var aiCount: Int
    @Binding var difficulty: Int
    @Binding var blindIncrease: Bool
    @Binding var cards: [Int]// = Array(1...52).shuffled()
    @Binding var flop:  [Int]// = []
    @Binding var turn:  [Int]// = []
    @Binding var river: [Int]// = []
    @Binding var playerCards: [[Int]]// = []
    @Binding var playerChips: [Int]
    @Binding var currentState: Int// = 0    //Pre-flop, Flop, Turn, River
    @Binding var bestHands: [[Int]]// = [[0], [0], [0], [0], [0], [0]]
    @Binding var bigBlind: Int

    @State private var communityCards: [Int] = []
    @State private var callSize: Int = 20
    @State private var playerState: [Int] = [0, 0, 0, 0, 0, 0]
    @State private var playerCalls: [Int] = [0, 0, 0, 0, 0, 0]
    @State private var playerCallChips: [Int] = [0, 0, 0, 0, 0, 0]
    @State private var playerRaiseSize: Int = 20 
    @State private var winRate: [Float] = [0, 0, 0, 0, 0, 0]
    @State private var raiseSlider: Double = 40 //Slider specifies floating point type
    @State private var minRaise: Int = 40
    @State private var pots: [Int] = [0, 0, 0, 0, 0] // Maximum of 1 main pot and 4 side pots
    @State private var potPlayers: [[Bool]] = [[ true,  true,  true,  true,  true,  true], 
                                               [false, false, false, false, false, false], 
                                               [false, false, false, false, false, false], 
                                               [false, false, false, false, false, false], 
                                               [false, false, false, false, false, false]]
    @State private var potNum: Int = 0

    // 4 2 1 3 5 -> Ai action order

    let preFlopState: Int = 0
    let flopState: Int = 1
    let turnState: Int = 2
    let riverState: Int = 3

    let playerAction: Int = -1
    let wait: Int = 0
    let fold: Int = 1
    let call: Int = 2
    let check: Int = 3
    let raise: Int = 4
    let allIn: Int = 5

    let blindSize: Int = 20

    let actionOrder: [[Int]] = 
        [[0], // Placeholder, won't ever have only the player
         [0, 1], 
         [0, 2, 1],
         [0, 2, 1, 3],
         [0, 4, 2, 1, 3],
         [0, 4, 2, 1, 3, 5]]

    var body: some View {
        Button(action: onBack){
            Image(uiImage: loadImage("assets/Back.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 45)
        }
            .position(x: 70, y: 30)

        //Community cards
        let communityCardsScale: CGFloat = 1.5
        HStack{
            ForEach(flop, id: \.self){ index in
                Image(uiImage: loadImage(indexToCard(index: index))!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * communityCardsScale, height: 70 * communityCardsScale)
                .opacity(currentState > 0 ? 1 : 0)
            }
            ForEach(turn, id: \.self){ index in
                Image(uiImage: loadImage(indexToCard(index: index))!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * communityCardsScale, height: 70 * communityCardsScale)
                .opacity(currentState > 1 ? 1 : 0)
            }
            ForEach(river, id: \.self){ index in
                Image(uiImage: loadImage(indexToCard(index: index))!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * communityCardsScale, height: 70 * communityCardsScale)
                .opacity(currentState > 2 ? 1 : 0)
            }
        }
            .frame(alignment: .center)
            .offset(y: 250)

        HStack{
            Button("Fold", action: {
                playerState[0] = fold
            })
                .disabled(playerState[0] != playerAction)
            Button("Call", action: {
                playerChips[0] -= callSize
                playerState[0] = call
            })
                .disabled(playerState[0] != playerAction)
            Button("Raise", action: {
                playerRaiseSize = Int(raiseSlider)
                playerChips[0] -= playerRaiseSize
                minRaise = playerRaiseSize + (playerRaiseSize - callSize)
                callSize = playerRaiseSize
                playerState[0] = raise
            })
                .disabled(!(callSize < playerChips[0]) || playerState[0] != playerAction)
            Button("All-In", action: {
                playerChips[0] = 0
                playerState[0] = allIn
            })
                .disabled(playerChips[0] == 0 || playerState[0] != playerAction)
        }
            .buttonStyle(.bordered)
            .frame(alignment: .center)
            .offset(y: 300)

        //Player
        let playerCardsScale: CGFloat = 1.5
        HStack{
            VStack{
                Text(handText(handType: bestHands[0][0]) + "\n\(winRate[0])")//"\(monteCarlo(playerCards: playerCards[0], communityCards: communityCards, opponentCount: aiCount))")
                    .font(.system(size: 12))
                    .bold()
                    .foregroundStyle(.blue)
                    .multilineTextAlignment(.center)
                HStack{
                    ForEach(playerCards[0], id: \.self){ index in
                        Image(uiImage: loadImage(indexToCard(index: index))!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50 * playerCardsScale, height: 70 * playerCardsScale)
                    }
                }
            }
            Spacer()
            VStack{
                Text("Raise Chips:\n$ \(String(format: "%.0f", raiseSlider))")
                    .font(.system(size: 24))
                    .bold()
                    .foregroundStyle(.blue)
                    .multilineTextAlignment(.center)
                Slider(value: $raiseSlider, in: Double(minRaise)...Double(max(playerChips[0]-1, minRaise+1)), step: 1)
                    .disabled(!(minRaise < playerChips[0]))
                    .frame(width: 180)
                Text("$ \(playerChips[0])")
                    .font(.system(size: 24))
                    .bold()
                    .foregroundStyle(.yellow)
                    .multilineTextAlignment(.center)
            }
        }
            .frame(width: 380, height: 150, alignment: .center)
            .padding()
            .offset(y: 300)

        //AIs
        let aiCardsScale: CGFloat = 1
        GeometryReader{ geo in
            let aiPositions: [[CGFloat]] = [[geo.size.width/2,      -380], 
                                            [geo.size.width/2-150,  -380], 
                                            [geo.size.width/2+150,  -380], 
                                            [geo.size.width/2-150,  -230], 
                                            [geo.size.width/2+150,  -230]]
            ForEach(1 ... aiCount, id: \.self){ index1 in
                VStack{
                    // Text(handText(handType: bestHands[index1][0]))
                    //     .font(.system(size: 12))
                    //     .bold()
                    //     .foregroundStyle(.blue)
                    //     .multilineTextAlignment(.center)
                    Text("$ \(playerChips[index1])")
                        .font(.system(size: 12))
                        .bold()
                        .foregroundStyle(.yellow)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 0){
                        ForEach(playerCards[index1], id: \.self){ index2 in
                            Image(uiImage: loadImage(indexToCard(index: index2))!)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50 * aiCardsScale, height: 70 * aiCardsScale)
                        }
                    }
                    Text("\(String(format: "%.2f", winRate[index1]))")
                        .font(.system(size: 12))
                        .bold()
                        .foregroundStyle(.blue)
                        .multilineTextAlignment(.center)
                    // Text(actionText(action: playerState[index1], amount: playerCalls[index1]))
                    //     .font(.system(size: 12))
                    //     .bold()
                    //     .foregroundStyle(.yellow)
                    //     .multilineTextAlignment(.center)
                    //     .opacity(playerState[index1] == -1 ? 0 : 1)
                }
                    .position(x: aiPositions[index1-1][0], y: aiPositions[index1-1][1])
            }
        }

        Button(action: {
            if(currentState == 3){
                currentState = 0
                playerCards = []
                bestHands = [[0], [0], [0], [0], [0], [0]]
                playerState = [0, 0, 0, 0, 0, 0]
                playerCalls = [0, 0, 0, 0, 0, 0]
                resetCards(cards: &cards, flop: &flop, turn: &turn, river: &river)
                dealCards(cards: &cards, playerCards: &playerCards, aiCount: aiCount)
            }
            else{
                callSize = 0
                currentState = currentState + 1
                playerState = [0, 0, 0, 0, 0, 0]
                playerCalls = [0, 0, 0, 0, 0, 0]
                for i: Int in 0...aiCount{
                    winRate[i] = 
                        monteCarlo(playerCards: playerCards[i], 
                                   communityCards: communityCards, 
                                   opponentCount: aiCount)
                }
                let order: [Int] = actionOrder[aiCount]
                var actionComplete: Bool = false
                var i: Int = 0
                let current: Int = order[(i + bigBlind) % (aiCount + 1)]
                while(!actionComplete){
                    if (current == 0){
                        if(playerState[0] != fold && playerState[0] != allIn){
                            playerState[0] = wait
                            while(playerState[0] == wait){ /* Wait for player action */}
                            // switch(playerState[0]){
                            //     case wait:
                            // }
                        }
                    }
                    else{
                        playerState[current] = 
                            aiAction(cards: playerCards[current], 
                                    community: communityCards, 
                                    chips: &playerChips[current], 
                                    odds: winRate[current], 
                                    minCall: callSize)[0]
                    }
                    actionComplete = true
                    for i: Int in 0 ..< aiCount+1{
                        if(playerState[i] != fold || 
                           playerState[i] != allIn ||
                           playerState[i] == wait){
                            actionComplete = false
                        }
                    }
                    if(actionComplete){
                        break
                    }
                    i += 1
                }
                
            }
            switch currentState{
                case preFlopState: communityCards = []
                case flopState: communityCards = flop
                case turnState: communityCards = flop + turn
                case riverState: communityCards = flop + turn + river
                default: communityCards = []
            }
            bestHands = checkHand(cards: playerCards, community: communityCards)
        }){
            Image(uiImage: loadImage("assets/Start.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
        }
            .buttonRepeatBehavior(.enabled)
            .position(x: 220, y: -300)

    }
}