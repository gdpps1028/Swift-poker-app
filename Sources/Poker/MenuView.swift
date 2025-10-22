import SwiftUI

struct MenuView: View {

    var onStartGame: () -> Void = {}
    var onSettings: () -> Void = {}
    var onStats: () -> Void = {}
    var onBlackJack: () -> Void = {}

    var body: some View {
        VStack {
            Text("Poker")
                .font(.system(size: 96))
                .bold()
                .foregroundStyle(.purple)
            HStack (spacing: 20) {
                Button(action: onSettings){
                    Image(uiImage: loadImage("assets/Settings.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                }
                Button(action: onStartGame){
                    Image(uiImage: loadImage("assets/Start.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                }
                Button(action: onStats){
                    Image(uiImage: loadImage("assets/Stats.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                }
            }
            Button(action: onBlackJack){
                Image(uiImage: loadImage("assets/cards/13S.png")!)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 140)
            }
            .padding()
        }
        .padding()
    }
}