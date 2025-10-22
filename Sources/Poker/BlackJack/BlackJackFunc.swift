func blackJackDeal(cards: inout [Int], playerCards: inout [[Int]], dealerCards: inout [Int]){
    playerCards[0].append(cards.removeFirst())
    dealerCards.append(cards.removeFirst())
    playerCards[0].append(cards.removeFirst())
    dealerCards.append(cards.removeFirst())
    return
}

func addCard(cards: inout [Int], deck: inout [Int]){
    deck.append(cards.removeFirst())
}

func checkNum(deck: [Int]) -> Int{
    var point: Int = 0
    var pointLow: Int = 0
    for card: Int in deck{
        if((card-1)/4 + 1 == 1){
            point += 11
            pointLow += 1
        }
        else{
            point += ((card-1)/4 + 1) > 10 ? 10 : ((card-1)/4 + 1)
            pointLow += ((card-1)/4 + 1) > 10 ? 10 : ((card-1)/4 + 1)
        }
    }
    if(point > 21) {
        return pointLow
    }
    return point
}

func checkState(point: Int) -> Int{
    if(point == 21){
        return 2
    }
    else if(point > 21){
        return 1
    }
    return 0
}

func payOut(money: inout Int, bet: Int, win: Bool){
    if(win){
        money = money + bet
    }
    else{
        money = money - bet
    }
    return
}

func dealerPlay(cards: inout [Int], deck: inout [Int], dealerNum: inout Int, dealerState: inout Int){
    dealerNum = checkNum(deck: deck)
    dealerState = checkState(point: dealerNum)
    if(dealerState == 0){
        if(checkNum(deck: deck) < 17){
            addCard(cards: &cards, deck: &deck)
        }
        else{
            dealerState = 3
        }
    }
    return
}