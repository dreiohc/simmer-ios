//
//  RecipeService.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import Foundation

enum RecipeError: Error, LocalizedError {
  case fileNotFound
  case decodingError(Error)
  
  var errorDescription: String? {
    switch self {
    case .fileNotFound:
      return "Could not find the recipes data file."
    case .decodingError(let error):
      return "Failed to process recipe data: \(error.localizedDescription)"
    }
  }
}

protocol RecipeServiceProtocol {
  func fetchRecipes() async throws -> [Recipe]
}

final class RecipeService: RecipeServiceProtocol {
  func fetchRecipes() async throws -> [Recipe] {
    
#if DEBUG
    try? await Task.sleep(nanoseconds: 300_000_000) // simulated latency only
#endif
    
    guard let url = Bundle.main.url(forResource: "recipes", withExtension: "json") else {
      throw RecipeError.fileNotFound
    }
    
    do {
      let data = try Data(contentsOf: url)
      let decoder = JSONDecoder()
      return try decoder.decode([Recipe].self, from: data)
    } catch {
      throw RecipeError.decodingError(error)
    }
  }
}
