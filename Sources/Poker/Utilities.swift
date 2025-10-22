import SwiftUI

func loadImage(_ path: String) -> UIImage? {
    guard let
        url: URL = Bundle.module.url(forResource: path, withExtension: nil)
    else {
        return nil
    }
    return UIImage(contentsOfFile: url.path)
}

func indexToCard(index: Int) -> String {
    var suit: String
    switch((index-1)%4){
        case 0: suit = "C"
        case 1: suit = "D"
        case 2: suit = "H"
        case 3: suit = "S"
        default: suit = ""
    }
    return "assets/cards/" + "\((index-1)/4+1)" + suit + ".png"
}