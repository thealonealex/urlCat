//
//  urlCatApp.swift
//  urlCat
//
//  Created by Alex on 7/9/26.
//

import SwiftUI
import SFGiant

@main
struct urlCatApp: App {
    @State
    var toggleState:Bool = true
    var body: some Scene {
        Settings{
            SettingsView()
        }
        
        GiantMenuBarExtra("Menubar" ,icon: toggleState ? SFName(.clipboard(container: .wand.and.sparkles).fill) : SFName(.clipboard(container: .wand.and.sparkles).slash)) {
            MenubarView(cleaningEnabled: $toggleState)
        }
        .contentTransition(.symbolEffect(.replace.magic(fallback: .downUp)))
    }
}
