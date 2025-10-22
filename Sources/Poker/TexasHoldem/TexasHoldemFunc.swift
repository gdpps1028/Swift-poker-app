
func resetCards(cards: inout [Int], flop: inout [Int], turn: inout [Int], river: inout [Int]) {
    cards = Array(1...52).shuffled()
    flop  = Array(cards.prefix(3))
    for _ in 0 ... 2{
        cards.removeFirst()
    }
    turn  = Array(cards.prefix(1))
    cards.removeFirst()
    river = Array(cards.prefix(1))
    cards.removeFirst()
    // flop = [16, 21, 28]
    // flop = [3, 1, 4]
    // turn = [20]
    // river = [15]
    return
}

func dealCards(cards: inout [Int], playerCards: inout [[Int]], aiCount: Int) {
    for _ in 0 ... aiCount{
        playerCards.append(Array(cards.prefix(2)))
        // playerCards.append([12, 2])
        for _ in 0 ... 1{
            cards.removeFirst()
        }
    }
    return
}

func checkHand(cards: [[Int]], community: [Int]) -> [[Int]]{
    let highCard: Int       = 0
    let pair: Int           = 1
    let twoPair: Int        = 2
    let threeOfAKind: Int   = 3
    let straight: Int       = 4
    let flush: Int          = 5
    let fullHouse: Int      = 6
    let fourOfAKind: Int    = 7
    let straightFlush: Int  = 8

    var bestHands: [[Int]] = []

    for thisHand: [Int] in cards{

        var hand: [Int] = thisHand + community
        let size: Int = community.count + 2
        var currentBest: [Int] = []
        var kicker: [Int] = []
        var found: Bool = false
        
        // Consider Ace as the highest rank 
        for index: Int in 0 ... hand.count-1{
            if ((hand[index]-1)/4 == 0){
                hand.append(hand[index] + 52)
            }
        }

        hand.sort(by: >)

        if (size > 2){

            // Straight Flush
            // Use hand.count instead of size due to straights with rank 5 4 3 2 A 
            for start: Int in 0 ... hand.count-5{
                currentBest = [hand[start]]
                let suit: Int = (hand[start]-1)%4
                var rank: Int = (hand[start]-1)/4
                for next: Int in start+1 ... hand.count-1{
                    if((hand[next]-1)%4 == suit && (hand[next]-1)/4 == rank-1){
                        rank = rank-1
                        currentBest.append(hand[next])
                    }
                    if(currentBest.count == 5){
                        bestHands.append([straightFlush] + currentBest.map{(($0-1) % 52)+1})
                        found = true
                        break
                    }
                }
                if(found){
                    break
                }
            }
            if(found){
                continue
            }

            // Four of a kind
            currentBest = []
            var FOAK: [Int] = []
            found = false
            for start: Int in 0 ... size-4{
                let rank: Int = (hand[start]-1)/4
                if((hand[start+1]-1)/4 == rank &&
                (hand[start+2]-1)/4 == rank &&
                (hand[start+3]-1)/4 == rank){
                    FOAK.append(hand[start])
                    FOAK.append(hand[start+1])
                    FOAK.append(hand[start+2])
                    FOAK.append(hand[start+3])
                    found = true
                    for handIndex: Int in 0 ... size-1{
                        if(hand[handIndex] != FOAK[0] && hand[handIndex] != FOAK[1] &&
                        hand[handIndex] != FOAK[2] && hand[handIndex] != FOAK[3]){
                            kicker = [hand[handIndex]]
                            break
                        }
                    }
                    
                    currentBest = FOAK + kicker
                    bestHands.append([fourOfAKind] + currentBest.map{(($0-1) % 52)+1})
                    break
                }
            }
            if(found){
                continue
            }

            // Full House
            currentBest = []
            var bestTOAK: [Int] = []
            var bestPair: [Int] = []
            var TOAKFound: Bool = false
            var pairFound: Bool = false
            var ranks: [[Int]] = Array(repeating: [], count: 14)
            for index: Int in 0 ... size-1{
                let rank: Int = (hand[index]-1)/4
                ranks[rank].append(hand[index])
            }
            ranks.reverse()
            for rank: [Int] in ranks{
                if(rank.count == 3 && !TOAKFound){
                    TOAKFound = true
                    bestTOAK = rank
                }
                else if(rank.count >= 2 && !pairFound){
                    pairFound = true
                    bestPair = Array(rank.prefix(2))
                }
                if(TOAKFound && pairFound){
                    currentBest = bestTOAK + bestPair
                    bestHands.append([fullHouse] + currentBest.map{(($0-1) % 52)+1})
                    found = true
                    break
                }
            }
            if(found){
                continue
            }

            // Flush
            currentBest = []
            for start: Int in 0 ... size-5{
                currentBest = [hand[start]]
                let suit: Int = (hand[start]-1)%4
                for next: Int in start+1 ... size-1{
                    if((hand[next]-1)%4 == suit){
                        currentBest.append(hand[next])
                    }
                    if(currentBest.count == 5){
                        bestHands.append([flush] + currentBest.map{(($0-1) % 52)+1})
                        found = true
                        break
                    }
                }
                if(found){
                    break
                }
            }
            if(found){
                continue
            }

            // Straight
            currentBest = []
            for start: Int in 0 ... hand.count-5{
                currentBest = [hand[start]]
                var rank: Int = (hand[start]-1)/4
                for next: Int in start+1 ... hand.count-1{
                    if((hand[next]-1)/4 == rank-1){
                        rank = rank-1
                        currentBest.append(hand[next])
                    }
                    if(currentBest.count == 5){
                        bestHands.append([straight] + currentBest.map{(($0-1) % 52)+1})
                        found = true
                        break
                    }
                }
                if(found){
                    break
                }
            }
            if(found){
                continue
            }


            // Three of a kind
            currentBest = []
            kicker = []
            ranks = Array(repeating: [], count: 14)
            var TOAK: [Int] = []
            for card: Int in hand {
                let rank: Int = (card-1)/4
                ranks[rank].append(card)
            }
            ranks.reverse()
            for rank: [Int] in ranks {
                if(rank.count == 3){
                    TOAK = Array(rank.prefix(3))
                    found = true
                    for card: Int in hand{
                        if !TOAK.contains(card){
                            kicker.append(card)
                        }
                        if(kicker.count == 2){
                            currentBest = TOAK + kicker
                            bestHands.append([threeOfAKind] + currentBest.map{(($0-1) % 52)+1})
                            break
                        }
                    }
                    break
                }
            }
            if(found){
                continue
            }

            // Two pair
            currentBest = []
            kicker = []
            var bestPair1: [Int] = []
            var bestPair2: [Int] = []
            var pairFound1: Bool = false
            var pairFound2: Bool = false
            ranks = Array(repeating: [], count: 14)
            for card: Int in hand {
                let rank: Int = (card-1)/4
                ranks[rank].append(card)
            }
            ranks.reverse()
            for rank: [Int] in ranks {
                if(rank.count >= 2 && !pairFound1){
                    pairFound1 = true
                    bestPair1 = Array(rank.prefix(2))
                }
                else if(rank.count >= 2 && !pairFound2){
                    pairFound2 = true
                    bestPair2 = Array(rank.prefix(2))
                }
                if(pairFound1 && pairFound2){
                    for card: Int in hand {
                        if(!bestPair1.contains(card) && !bestPair2.contains(card)){
                            kicker.append(card)
                            break
                        }
                    }
                    currentBest += bestPair1 + bestPair2 + kicker
                    bestHands.append([twoPair] + currentBest.map{(($0-1) % 52)+1})
                    found = true
                    break
                }
            }
            if(found){
                continue
            }
        }

        // Pair
        currentBest = []
        kicker = []
        var bestPair: [Int] = []
        var ranks: [[Int]] = Array(repeating: [], count: 14)
        for card: Int in hand {
            let rank: Int = (card-1)/4
            ranks[rank].append(card)
        }
        ranks.reverse()
        for rank: [Int] in ranks {
            if(rank.count >= 2){
                bestPair = Array(rank.prefix(2))
                for card: Int in hand {
                    if(!bestPair.contains(card) && kicker.count < 3){
                        kicker.append(card)
                    }
                    if(kicker.count == 3){
                        break
                    }
                }
                found = true
                currentBest = bestPair + kicker
                bestHands.append([pair] + currentBest.map{(($0-1) % 52)+1})
            }
        }
        if(found){
            continue
        }

        currentBest = []
        currentBest += hand[0 ... min(size-1, 4)]
        bestHands.append([highCard] + currentBest.map{(($0-1) % 52)+1})
    }
    return bestHands
}

func handText(handType: Int) -> String{
    switch handType{
        case 0: return "High Card"
        case 1: return "Pair"
        case 2: return "Two Pair"
        case 3: return "Three Of A Kind"
        case 4: return "Straight"
        case 5: return "Flush"
        case 6: return "Full House"
        case 7: return "Four Of A Kind"
        case 8: return "Straight Flush"
        default: return ""
    }
}