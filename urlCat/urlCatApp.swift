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
    @AppStorage("cleanList") var cleanList: [String] = ["si", "stkn", "utm_source"]
    @AppStorage("fixList") var fixList: [String:String] = [
        "x.com":"ililx.com",
        "bsky.app":"fxbsky.app",
        "twitter.com": "ililx.com"
    ]
    var body: some Scene {
        Settings{
            SettingsView(cleanList: $cleanList, fixList: $fixList)
        }
        
        GiantMenuBarExtra("Menubar" ,icon: toggleState ? (cleaned ? SFName(.clipboard(container: .wand.and.sparkles).fill) : SFName(.clipboard(container: .cat).fill)) : SFName(.clipboard(container: .cat).slash)) {
            MenubarView(cleaningEnabled: $toggleState, cleanList: $cleanList, fixList: $fixList, presentSparkles: $cleaned)
        }
        .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
    }
}
