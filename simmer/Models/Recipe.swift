//
//  Recipe.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import Foundation

struct Recipe: Identifiable, Decodable, Hashable {
  let id: String
  let title: String
  let description: String
  let servings: Int
  let ingredients: [String]
  let instructions: [String]
  let isVegetarian: Bool
}
