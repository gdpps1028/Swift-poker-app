import SwiftUI

struct SettingsView: View {

    var onBack: () -> Void = {}

    var body: some View {
        Button(action: onBack){
            Image(uiImage: loadImage("assets/Back.png")!)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 30)
        }
            .position(x: 80, y: 50)
        Text("Settings, WIP")
            .frame(maxWidth: .infinity, alignment: .center)
    }
}