import SwiftUI

struct BlackJackView: View {

    var onBack: () -> Void = {}

    @Binding var cards: [Int]// = Array(1...52).shuffled()
    @Binding var playerCards: [[Int]]
    @Binding var dealerCards: [Int]
    @Binding var playerState: Int   // CanMove, Bust, BlackJack, Stand
    @Binding var dealerState: Int   // CanMove, Bust, BlackJack, Stand
    @Binding var dealerTurn: Bool
    @Binding var betted: Bool
    @Binding var money: Int

    @State private var playerNum: Int = 0
    @State private var dealerNum: Int = 0
    @State private var bet: Int = 5
    @State private var roundEnd: Bool = false

    let CanMove: Int = 0
    let Busted: Int = 1
    let BlackJack: Int = 2
    let Stand: Int = 3
    let FontSize: CGFloat = 32

    var body: some View {
        Button(action: onBack){
            Image(uiImage: loadImage("assets/Back.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 45)
        }
            .position(x: 70, y: 30)
        VStack(){
            if(betted && roundEnd){
                if(dealerState == BlackJack && playerState == BlackJack){
                    Text("Draw, both BlackJacks")
                        .font(.system(size: FontSize))
                        .bold()
                        .foregroundStyle(.white)
                }
                else if(dealerState == BlackJack){
                    Text("Dealer BlackJack, You Lose")
                        .font(.system(size: FontSize))
                        .bold()
                        .foregroundStyle(.red)
                }
                else if(dealerState == Busted){
                    Text("Dealer Busted, You Win")
                        .font(.system(size: FontSize))
                        .bold()
                        .foregroundStyle(.green)
                }
                else if(playerState == Busted){
                    Text("Busted, You Lose")
                        .font(.system(size: FontSize))
                        .bold()
                        .foregroundStyle(.red)
                }
                else if(playerState == BlackJack){
                    Text("BlackJack, You Win")
                        .font(.system(size: FontSize))
                        .bold()
                        .foregroundStyle(.green)
                }
                else if(playerState == Stand && dealerState == Stand){
                    if(playerNum > dealerNum){
                        Text("You Win, \(playerNum) > \(dealerNum)")
                            .font(.system(size: FontSize))
                            .bold()
                            .foregroundStyle(.green)
                    }
                    else if(playerNum < dealerNum){
                        Text("You Lose, \(playerNum) < \(dealerNum)")
                            .font(.system(size: FontSize))
                            .bold()
                            .foregroundStyle(.red)
                    }
                    else{
                        Text("Draw, \(playerNum) = \(dealerNum)")
                            .font(.system(size: FontSize))
                            .bold()
                            .foregroundStyle(.white)
                    }
                }
            }
            else{
                Text("")
                    .font(.system(size: FontSize))
                    .bold()
                    .foregroundStyle(.white)
            }

            let dealerCardsScale: CGFloat = min(1.5, CGFloat(7.5/Double(dealerCards.count)))
            //Dealer
            HStack(spacing: 8*dealerCardsScale/1.5){
                ForEach(dealerCards.indices, id: \.self) { i in
                    if (i == 0 && !dealerTurn) {
                        // First dealer card is hidden
                        Image(uiImage: loadImage("assets/CardBack.png")!)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50 * dealerCardsScale, height: 70 * dealerCardsScale)
                            .opacity(betted ? 1 : 0)
                    } else {
                        // Show actual card
                        Image(uiImage: loadImage(indexToCard(index: dealerCards[i]))!)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 50 * dealerCardsScale, height: 70 * dealerCardsScale)
                            .opacity(betted ? 1 : 0)
                    }
                }
            }
                .frame(height: 105)
            Text("$"+"\(money)")
                .font(.system(size: 48))
                .bold()
                .foregroundStyle(.white)
                .frame(width: 200, height: 60)
            HStack{
                //Lower bet
                Button(action: {
                    if (bet > 5){
                        bet = bet - 5;
                    }
                }){
                    Image(uiImage: loadImage("assets/Minus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(bet > 5 ? 0.0 : 1.0)
                        .disabled(bet > 5 || betted ? true : false)
                        .opacity(betted ? 0.0 : 1.0)
                }
                .buttonRepeatBehavior(.enabled)
                Text("$"+"\(bet)")
                    .font(.system(size: 48))
                    .bold()
                    .foregroundStyle(.white)
                    .frame(width: 200, height: 60)
                //Add to bet
                Button(action: {
                    if (bet+5 <= money){
                        bet = bet + 5;
                    }
                }){
                    Image(uiImage: loadImage("assets/Plus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(bet+5 <= money ? 0.0 : 1.0)
                        .disabled(bet+5 <= money || betted ? true : false)
                        .opacity(betted ? 0.0 : 1.0)
                }
                .buttonRepeatBehavior(.enabled)
            }
            //Bet
            Button(action: {
                betted = true
                dealerNum = checkNum(deck: dealerCards)
                dealerState = checkState(point: dealerNum)
                playerNum = checkNum(deck: playerCards[0])
                playerState = checkState(point: playerNum)
                if(dealerState == BlackJack){
                    if(playerState != BlackJack){
                        payOut(money: &money, bet: bet, win: false)
                    }
                    roundEnd = true
                    dealerTurn = true
                }
                else if(playerState == BlackJack){
                    if(dealerState != BlackJack){
                        payOut(money: &money, bet: bet + bet/2, win: true)
                    }
                    roundEnd = true
                    dealerTurn = true
                }
            }){
                Image(uiImage: loadImage("assets/Start.png")!)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .disabled(betted ? true : false)
                    .opacity(betted ? 0.0 : 1.0)
            }

            //Player
            let playerCardsScale: CGFloat = min(1.5, CGFloat(7.5/Double(playerCards[0].count)))
            HStack(spacing: 8*playerCardsScale/1.5){
                ForEach(playerCards[0], id: \.self){ index in
                    Image(uiImage: loadImage(indexToCard(index: index))!)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50 * playerCardsScale, height: 70 * playerCardsScale)
                    .opacity(betted ? 1 : 0)
                }
            }
                .frame(height: 105)
            HStack{
                //Stand
                Button(action: {
                    Task{
                        playerState = 3;
                        dealerTurn = true
                        dealerNum = checkNum(deck: dealerCards)
                        dealerState = checkState(point: dealerNum)
                        while(dealerState == CanMove){
                            try? await Task.sleep(nanoseconds: 700_000_000)
                            dealerPlay(cards: &cards, deck: &dealerCards, dealerNum: &dealerNum, dealerState: &dealerState)
                        }
                        roundEnd = true
                        if(dealerState == BlackJack){
                            payOut(money: &money, bet: bet, win: false)
                        }
                        else if(dealerState == Busted){
                            payOut(money: &money, bet: bet, win: true)
                        }
                        else if(playerState == Busted){
                            payOut(money: &money, bet: bet, win: false)
                        }
                        else if(playerState == BlackJack){
                            payOut(money: &money, bet: bet + bet/2, win: true)
                        }
                        else if(playerState == Stand && dealerState == Stand){
                            if(playerNum > dealerNum){
                                payOut(money: &money, bet: bet, win: true)
                            }
                            else if(playerNum < dealerNum){
                                payOut(money: &money, bet: bet, win: false)
                            }
                        }
                        if(money <= 0){
                            onBack()
                        }
                        if(bet > money){
                            bet = money
                        }
                    }
                }){
                    Image(uiImage: loadImage("assets/Check.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .grayscale(playerState == 0 ? 0.0 : 1.0)
                        .opacity(betted && !roundEnd ? 1.0 : 0.0)
                }
                    .disabled(betted && !roundEnd ? false : true)
                //Hit
                Button(action: {
                    if(playerState == 0){
                        addCard(cards: &cards, deck: &playerCards[0])
                        playerNum = checkNum(deck: playerCards[0])
                        playerState = checkState(point: playerNum)
                        if(playerState != 0){
                            dealerTurn = true
                            roundEnd = true
                            if(playerState == Busted){
                                payOut(money: &money, bet: bet, win: false)
                            }
                            else if(playerState == BlackJack){
                                if(dealerState != BlackJack){
                                    payOut(money: &money, bet: bet + bet/2, win: true)
                                }
                            }
                            if(money <= 0){
                                onBack()
                            }
                            if(bet > money){
                                bet = money
                            }
                        }
                    }
                }){
                    Image(uiImage: loadImage("assets/Start.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .grayscale(playerState == 0 ? 0.0 : 1.0)
                        .opacity(betted && !roundEnd ? 1.0 : 0.0)
                }
                    .disabled(betted && !roundEnd ? false : true)
            }
            Button(action: {
                cards = Array(1...52).shuffled()
                playerCards[0] = []
                dealerCards = []
                blackJackDeal(cards: &cards, playerCards: &playerCards, dealerCards: &dealerCards)
                playerNum = checkNum(deck: playerCards[0])
                dealerNum = checkNum(deck: dealerCards)
                playerState = 0
                dealerState = 0
                dealerTurn = false
                betted = false
                roundEnd = false
            }){
                Image(uiImage: loadImage("assets/Right.png")!)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                    .opacity(betted && roundEnd ? 1.0 : 0.0)
            }
                .disabled(betted && roundEnd ? false : true)
        }
            .offset(y: -50)
    }
}

