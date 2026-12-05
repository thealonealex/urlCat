//
//  SettingsView.swift
//  urlCat
//
//  Created by Alex on 10/10/26.
//

import SwiftUI

struct SettingsView: View {
    //UserDefaults & AppStorage
    var body: some View {
        //TODO: Use a TabView
        TabView{
            Tab("General", systemImage: "gear"){
                Text("Come follow me into the dark")
                Text("With your heart as the ark")
                Text("Which shall shine you the way")
            }
            Tab("Specific", systemImage: "cat"){
                Text("waiting for something to happen?")
            }
        }
        .scenePadding()
        .frame(maxWidth: 350, minHeight: 100)
    }
}

#Preview {
    SettingsView()
}
