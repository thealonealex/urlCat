//
//  SettingsView.swift
//  urlCat
//
//  Created by Alex on 10/10/26.
//

import SwiftUI

struct SettingsView: View {
    @Binding var cleanList:[String]
    @Binding var fixList:[String:String]
    @State var selection:String?
    @State var inputField:String = ""
    @State var secondInputField:String = ""
    @State var presentPopover:Bool = false
    var body: some View {
        TabView{
            Tab("General", systemImage: "gear"){
                Text("Come follow me into the dark")
                Text("With your heart as the ark")
                Text("Which shall shine you the way")
            }
            Tab("Clean", systemImage: "bubbles.and.sparkles.fill"){
                VStack{
                    HStack{
                        Text("Cleanable arguments")
                            .font(.title)
                        Spacer()
                    }
                    HStack{
                        Text("When these arguments are detected in a link, they will be removed")
                            .font(.caption)
                        Spacer()
                    }
                }.padding(2)
                
                EditableList(ids: cleanList, selection: $selection) {
                    inputField = ""
                    presentPopover = true
                } onEdit: { cleanString in
                    inputField = selection!
                    presentPopover = true
                } onRemove: { cleanString in
                    cleanList =  cleanList.filter { $0 != cleanString }
                } row: { cleanString in
                    Text(cleanString)
                }
                .sheet(isPresented: $presentPopover) {
                    VStack{
                        TextField("Clean argument", text: $inputField)
                            .padding(10)
                        Button(selection == nil ? "Add" : "Done"){
                            if selection == nil{
                                cleanList.append(inputField)
                            } else{
                                cleanList = cleanList.filter { $0 != selection}
                                cleanList.append(inputField)
                            }
                            presentPopover = false
                        }.disabled(inputField == "")
                        .padding(5)
                    }
                    .frame(width: 200, height: 100)
                }
                Spacer()
                

            }
            Tab("Fix", systemImage: "bandage"){
                VStack{
                    HStack{
                        Text("URLs to replace")
                            .font(.title)
                        Spacer()
                    }
                   
                    HStack{
                        Text("These URLs will be replaced with different ones to show better embeds")
                            .font(.caption)
                        Spacer()
                    }
                }.padding(2)
                EditableList(ids: [String](fixList.keys), selection: $selection) {
                    inputField = ""
                    secondInputField = ""
                    presentPopover = true
                } onEdit: { fixString in
                    inputField = selection!
                    secondInputField = fixList[selection!]!
                    presentPopover = true
                } onRemove: { fixString in
                    fixList.removeValue(forKey: fixString)
                } row: { fixString in
                    HStack{
                        Text(fixString)
                        Text("􀄫")
                        Text(fixList[fixString] ?? "")
                    }

                }
                .sheet(isPresented: $presentPopover) {
                    VStack{
                        VStack{
                            TextField("Original URL", text: $inputField)
                            TextField("Replace URL", text: $secondInputField)
                        }.padding(10)
                        Button(selection == nil ? "Add" : "Done"){
                            if selection == nil{
                                fixList[inputField] = secondInputField
                            } else{
                                fixList.removeValue(forKey: selection!)
                                fixList[inputField] = secondInputField
                            }
                            presentPopover = false
                        }.disabled(inputField == "" || secondInputField == "")
                        .padding(5)
                    }
                    .frame(width: 200, height: 150)
                }
                Spacer()
            }
        }
        .scenePadding()
        .frame(width: 500, height: 250)
    }
}
#Preview{
    @Previewable @State var cleanList: [String] = ["si", "stkn", "utm_source"]
    @Previewable @State  var fixList: [String:String] = [
        "x.com":"ililx.com",
        "bsky.app":"fxbsky.app",
        "twitter.com": "ililx.com"
    ]
    SettingsView(cleanList: $cleanList, fixList: $fixList)
}
