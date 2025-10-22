import SwiftUI

struct GameSettingsView: View {

    var onBack: () -> Void = {}
    var onStartGame: () -> Void = {}

    @Binding var aiCount: Int
    @Binding var difficulty: Int
    @Binding var blindIncrease: Bool

    var body: some View {
        Button(action: onBack){
            Image(uiImage: loadImage("assets/Back.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 45)
        }
            .position(x: 70, y: 30)
        VStack(spacing: 20){
            let maxAi: Int = 5
            let maxDiff : Int = 5
            Text("Player Count")
                .font(.system(size: 32))
                .bold()
                .foregroundStyle(.white)
            HStack{
                Button(action: {
                    if (aiCount > 1){
                        aiCount = aiCount - 1;
                    }
                }){
                    Image(uiImage: loadImage("assets/Minus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(aiCount == 1 ? 1.0 : 0.0)
                        .disabled(aiCount == 1 ? true : false)
                }
                Text("\(aiCount)")
                    .font(.system(size: 48))
                    .bold()
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                Button(action: {
                    if (aiCount < maxAi){
                        aiCount = aiCount + 1;
                    }
                }){
                    Image(uiImage: loadImage("assets/Plus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(aiCount == maxAi ? 1.0 : 0.0)
                        .disabled(aiCount == maxAi ? true : false)
                }
            }
            Text("Difficulty")
                .font(.system(size: 32))
                .bold()
                .foregroundStyle(.white)
            HStack{
                Button(action: {
                    if (difficulty > 1){
                        difficulty = difficulty - 1;
                    }
                }){
                    Image(uiImage: loadImage("assets/Minus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(difficulty == 1 ? 1.0 : 0.0)
                        .disabled(difficulty == 1 ? true : false)
                }
                Text("\(difficulty)")
                    .font(.system(size: 48))
                    .bold()
                    .foregroundStyle(.white)
                    .frame(width: 60, height: 60)
                Button(action: {
                    if (difficulty < maxDiff){
                        difficulty = difficulty + 1;
                    }
                }){
                    Image(uiImage: loadImage("assets/Plus.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .grayscale(difficulty == maxDiff ? 1.0 : 0.0)
                        .disabled(difficulty == maxDiff ? true : false)
                }
            }
            Text("Blind Increase")
                .font(.system(size: 32))
                .bold()
                .foregroundStyle(.white)
            Button(action: {
                blindIncrease = !blindIncrease
            }){
                if(blindIncrease){
                    Image(uiImage: loadImage("assets/Check.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                }
                else{
                    Image(uiImage: loadImage("assets/Uncheck.png")!)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                }
            }
            Spacer().frame(height: 40)
            Button(action: onStartGame){
                Image(uiImage: loadImage("assets/Start.png")!)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
            }
        }
        .offset(x: 0, y: -100)
        .padding()
    }
}