//
//  AppStorageExtensions.swift
//  urlCat
//
//  Created by Alex on 31/12/26.
//

import Foundation

// Source - https://stackoverflow.com/a/74535684
// Posted by user19735963
// Retrieved 2026-12-31, License - CC BY-SA 4.0

extension Array: @retroactive RawRepresentable where Element: Codable {
    public init?(rawValue: String) {
        guard let data = rawValue.data(using: .utf8),
              let result = try? JSONDecoder().decode([Element].self, from: data)
                else {
            return nil
        }
        self = result
    }
    
    public var rawValue: String {
        guard let data = try? JSONEncoder().encode(self),
              let result = String(data: data, encoding: .utf8)
                else {
            return "[]"
        }
        return result
    }
}

// Source - https://stackoverflow.com/a/72842479
// Posted by awct
// Retrieved 2026-12-31, License - CC BY-SA 4.0

extension Dictionary: @retroactive RawRepresentable where Key == String, Value == String {
    public init?(rawValue: String) {
        guard let data = rawValue.data(using: .utf8),  // convert from String to Data
              let result = try? JSONDecoder().decode([String:String].self, from: data)
                else {
            return nil
        }
        self = result
    }
    
    public var rawValue: String {
        guard let data = try? JSONEncoder().encode(self),   // data is  Data type
              let result = String(data: data, encoding: .utf8) // coerce NSData to String
                else {
            return "{}"  // empty Dictionary resprenseted as String
        }
        return result
    }
    
}
