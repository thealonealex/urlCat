//
//  UrlCleaning.swift
//  urlCat
//
//  Created by Alex on 8/9/26.
//

import Foundation

extension String{
    func clean(cleanList:[String]) -> String{
        let originalLink = self
        let splitLink = originalLink.split(separator: "?")
        
        //return the same link if there was no ? seperator detected (no trackers found)
        if splitLink.count == 1{
            return originalLink
        }
        
        var splitArguments = splitLink[1].split(separator: "&")
        for cleanElement in cleanList {
            if (splitArguments.count == 1){
                for i in 0...(splitArguments.count - 1){
                    if splitArguments[i].starts(with: cleanElement){
                        splitArguments.remove(at: i)
                        break
                    }
                }
            } else if !splitArguments.isEmpty{
                if splitArguments[0].starts(with: cleanElement){
                    splitArguments.remove(at: 0)
                    break
                }
            }
            
        }
        //add the removed ?
        if !splitArguments.isEmpty{
            splitArguments[0] = "?\(splitArguments[0])"
        }
        
        //combine into one url and return
        var finalLink:String = String(splitLink[0])
        for argument in splitArguments{
            finalLink += argument
        }
        return finalLink
    }
    
    func fixEmbed(replaceList:[String: String]) -> String{
        var originalLink = self
        if originalLink.starts(with: "https://www."){
            originalLink.removeFirst(12)
            let furtherSplitLink = originalLink.split(separator: "/")
            let domain = String(furtherSplitLink[0])
            let fixedDomain:String = replaceList[domain] ?? domain
            
            //combine into one url and return
            var finalLink:String = "https://www."
            finalLink += fixedDomain
            for i in 0...(furtherSplitLink.count - 2){
                finalLink += "/\(furtherSplitLink[i+1])"
            }
            return finalLink
        } else if originalLink.starts(with: "https://"){
            originalLink.removeFirst(8)
            let furtherSplitLink = originalLink.split(separator: "/")
            let domain = String(furtherSplitLink[0])
            let fixedDomain:String = replaceList[domain] ?? domain
            
            //combine into one url and return
            var finalLink:String = "https://"
            finalLink += fixedDomain
            if furtherSplitLink.count - 2 >= 0{
                for i in 0...(furtherSplitLink.count - 2){
                    finalLink += "/\(furtherSplitLink[i+1])"
                }
            }
            return finalLink
        }
        return originalLink
    }
}
