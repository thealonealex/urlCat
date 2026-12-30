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
    @State var toggleState:Bool = true
    @State var cleaned:Bool = false
    var body: some Scene {
        Settings{
            SettingsView()
        }
        
        GiantMenuBarExtra("Menubar" ,icon: toggleState ? (cleaned ? SFName(.clipboard(container: .wand.and.sparkles).fill) : SFName(.clipboard(container: .cat).fill)) : SFName(.clipboard(container: .cat).slash)) {
            MenubarView(cleaningEnabled: $toggleState, presentSparkles: $cleaned)
        }
        .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
    }
}
