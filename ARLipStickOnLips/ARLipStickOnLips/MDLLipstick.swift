//
//  MDLLipstick.swift
//  ARLipStickOnLips
//
//  Created by MI-161 on 18/03/24.
//

import Foundation
import UIKit

struct ListLipstick: Decodable {
    let lipsticks: [Lipstick]
}




struct Lipstick: Decodable {
    let color: String
    let id: String
    let name: String
}

func parseJSONData() -> [Lipstick]? {
    guard let url = Bundle.main.url(forResource: "lipstick", withExtension: "json") else {
        print("JSON file not found.")
        return nil
    }
    
    do {
        let jsonData = try Data(contentsOf: url)
        let lipsticks = try JSONDecoder().decode(ListLipstick.self, from: jsonData)
        return lipsticks.lipsticks
    } catch {
        print("Error parsing JSON: \(error)")
        return nil
    }
}

extension UIColor {
    convenience init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }
        
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}
