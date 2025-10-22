import SwiftUI

struct StatsView: View {

    var onBack: () -> Void = {}
    @State private var rank: Int = 2
    @State private var scale: CGFloat = 4

    var body: some View {
        Button(action: onBack){
            Image(uiImage: loadImage("assets/Back.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 45)
        }
            .position(x: 70, y: 30)
        let club:       String = "assets/cards/" + "\(rank)" + "C.png"
        let diamond:    String = "assets/cards/" + "\(rank)" + "D.png"
        let heart:      String = "assets/cards/" + "\(rank)" + "H.png"
        let spade:      String = "assets/cards/" + "\(rank)" + "S.png"
        VStack{
            HStack{
                Image(uiImage: loadImage(club)!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * scale, height: 70 * scale)
                Image(uiImage: loadImage(diamond)!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * scale, height: 70 * scale)
            }
            HStack{
                Image(uiImage: loadImage(heart)!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * scale, height: 70 * scale)
                Image(uiImage: loadImage(spade)!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 50 * scale, height: 70 * scale)
            }
            HStack{
                Button(action: {
                    if(rank > 2) {
                        rank = rank - 1
                    }
                    else if (rank == 1) {
                        rank = 13
                    }
                }){
                    Image(uiImage: loadImage("assets/Left.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .grayscale(rank == 2 ? 1.0 : 0.0)
                }
                Spacer().frame(width: 100)
                Button(action: {
                    if(rank < 13 && rank > 1) {
                        rank = rank + 1
                    }
                    else if (rank == 13) {
                        rank = 1
                    }
                }){
                    Image(uiImage: loadImage("assets/Right.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .grayscale(rank == 1 ? 1.0 : 0.0)
                }
            }
        }
            .offset(y: -50)
        // Text("Stats, WIP")
        //     .frame(maxWidth: .infinity, alignment: .center)
    }
}