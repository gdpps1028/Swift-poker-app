
func aiAction(cards: [Int], community: [Int], chips: inout Int, odds: Float, minCall: Int) -> [Int]{
    // let wait: Int = 0
    // let fold: Int = 1
    // let call: Int = 2
    // let check: Int = 3
    // let raise: Int = 4
    // let allIn: Int = 5
    // var action: Int = 0
    // var size: Int = 0
    // return [action, size] 
    return [0, 0] 
}

// func fold()

// func check()

// func call()

// func raise()

// func allIn()

func actionText(action: Int, amount: Int) -> String{

    let wait: Int = 0
    let fold: Int = 1
    let call: Int = 2
    let check: Int = 3
    let raise: Int = 4
    let allIn: Int = 5

    switch action{
        case wait: return ""
        case fold: return "Fold"
        case call: return "Call " + "\(amount)"
        case check: return "Check"
        case raise: return "Raise " + "\(amount)"
        case allIn: return "All In " + "\(amount)"
        default: return ""
    }
}