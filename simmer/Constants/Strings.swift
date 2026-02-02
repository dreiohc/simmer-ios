//
//  Strings.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import Foundation

enum Strings {
  enum Recipe {
    static let vegetarian = "Vegetarian"
    static let servings = "Servings"
    static let servingsFormat = "%d Servings"

    static func servingsText(_ count: Int) -> String {
      String(format: servingsFormat, count)
    }
  }
}
