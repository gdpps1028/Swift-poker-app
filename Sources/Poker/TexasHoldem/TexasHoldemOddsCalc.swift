func monteCarlo(playerCards: [Int], communityCards: [Int], opponentCount: Int) -> Float {
    var wins = 0
    let simulations: Int = 100

    for _ in 0..<simulations {
        // Build deck excluding used cards
        var deck: [Int] = Array(1...52)
        let used = playerCards + communityCards
        deck.removeAll(where: { used.contains($0) })
        deck.shuffle()

        // Complete community
        let remainingCommunity = 5 - communityCards.count
        if remainingCommunity > deck.count { continue } // not enough cards
        let simCommunity = communityCards + Array(deck.prefix(remainingCommunity))
        var idx = remainingCommunity

        // Deal opponents
        var opponents: [[Int]] = []
        for _ in 0..<opponentCount {
            if idx + 2 > deck.count { break } // safety
            let hand = Array(deck[idx..<idx+2])
            opponents.append(hand)
            idx += 2
        }
        if opponents.count < opponentCount { continue } // skip incomplete simulation

        // Evaluate hands
        let myEval = evaluate7Cards(playerCards + simCommunity)
        let oppEvals = opponents.map { evaluate7Cards($0 + simCommunity) }

        // Determine winner
        var allHands: [(rank: Int, tiebreaker: [Int])] = [(myEval.rank, myEval.tiebreaker)]
        allHands.append(contentsOf: oppEvals.map { ($0.rank, $0.tiebreaker) })

        let bestScoreTuple = allHands.min { lhs, rhs in
            if lhs.0 != rhs.0 { return lhs.0 < rhs.0 }
            return lhs.1.lexicographicallyPrecedes(rhs.1)
        }!

        // Check if player wins without tie
        if (allHands[0].0, allHands[0].1) == bestScoreTuple {
            if allHands.filter({ ($0.0, $0.1) == bestScoreTuple }).count == 1 {
                wins += 1
            }
        }
    }

    return Float(wins) / Float(simulations)
}


func evaluate7Cards(_ cards: [Int]) -> (rank: Int, tiebreaker: [Int]) {
    // Convert 1-indexed Ace-first cards to 0-indexed 2–Ace order
    let transformedCards = cards.map { (($0 + 47) % 52) }

    let ranksList = transformedCards.map { ($0 / 4) + 2 } // 2–14
    let suitsList = transformedCards.map { $0 % 4 }

    // Count ranks and suits
    var rankCount: [Int: Int] = [:]
    var suitCount: [Int: Int] = [:]
    for r in ranksList { rankCount[r, default: 0] += 1 }
    for s in suitsList { suitCount[s, default: 0] += 1 }

    // Flush check
    var isFlush = false
    var flushCards: [Int] = []
    for (s, count) in suitCount {
        if count >= 5 {
            isFlush = true
            flushCards = zip(ranksList, suitsList)
                .filter { $0.1 == s }
                .map { $0.0 }
                .sorted(by: >)
            break
        }
    }

    // Straight check
    let uniqueRanks = Array(Set(ranksList)).sorted(by: >)
    var straightHigh: Int? = nil
    var ranksForStraight = uniqueRanks
    if uniqueRanks.contains(14) { ranksForStraight.append(1) } // Ace-low straight

    if ranksForStraight.count >= 5 {
        for i in 0...(ranksForStraight.count - 5) {
            let window = Array(ranksForStraight[i..<i+5])
            if window[0] - window[4] == 4 {
                straightHigh = window[0]
                break
            }
        }
    }

    // Quads, trips, pairs
    let quads = rankCount.filter { $0.value == 4 }.map { $0.key }.sorted(by: >)
    let trips = rankCount.filter { $0.value == 3 }.map { $0.key }.sorted(by: >)
    let pairs = rankCount.filter { $0.value == 2 }.map { $0.key }.sorted(by: >)

    // Determine hand rank safely
    if isFlush && straightHigh != nil { return (1, [straightHigh!]) }
    if !quads.isEmpty {
        let kicker = ranksList.filter { $0 != quads[0] }.max() ?? quads[0]
        return (2, [quads[0], kicker])
    }
    if !trips.isEmpty && !pairs.isEmpty { return (3, [trips[0], pairs[0]]) }
    if isFlush { return (4, Array(flushCards.prefix(min(5, flushCards.count)))) }
    if let sh = straightHigh { return (5, [sh]) }
    if !trips.isEmpty {
        let kickers = Array(ranksList.filter { $0 != trips[0] }.sorted(by: >).prefix(2))
        return (6, [trips[0]] + kickers)
    }
    if pairs.count >= 2 {
        let topTwo = Array(pairs.prefix(2))
        let kicker = ranksList.filter { !topTwo.contains($0) }.max() ?? topTwo[0]
        return (7, topTwo + [kicker])
    }
    if pairs.count == 1 {
        let kickers = Array(ranksList.filter { $0 != pairs[0] }.sorted(by: >).prefix(3))
        return (8, [pairs[0]] + kickers)
    }
    let highCards = Array(ranksList.sorted(by: >).prefix(5))
    return (9, highCards)
}
