//
//  RecipeViewModel.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import Foundation
import Combine

class RecipeViewModel: ObservableObject {
  // MARK: - Properties
  @Published private(set) var recipes: [Recipe] = []
  @Published var isLoading = false
  @Published var errorMessage: String?
  private let service: RecipeServiceProtocol
  
  // MARK: - Filters
  
  @Published var searchText = ""
  @Published var isVegetarianOnly = false
  @Published var targetServings: Int? = nil
  @Published var includeIngredients = ""
  @Published var excludeIngredients = ""
  
  var filteredRecipes: [Recipe] {
    var result = recipes
    
    if !searchText.isEmpty {
      let query = searchText.lowercased()
      result = result.filter { recipe in
        let titleMatch = recipe.title.lowercased().contains(query)
        let descMatch = recipe.description.lowercased().contains(query)
        let instructionMatch = recipe.instructions.joined(separator: " ").lowercased().contains(query)
        return titleMatch || descMatch || instructionMatch
      }
    }
    
    if isVegetarianOnly {
      result = result.filter { $0.isVegetarian }
    }
    
    if let servings = targetServings {
      result = result.filter { $0.servings == servings }
    }
    
    let includes = parseCommaSeparated(includeIngredients)
    if !includes.isEmpty {
      result = result.filter { recipe in
        let ingString = recipe.ingredients.joined(separator: " ").lowercased()
        return includes.allSatisfy { ingString.contains($0) }
      }
    }
    
    
    let excludes = parseCommaSeparated(excludeIngredients)
    if !excludes.isEmpty {
      result = result.filter { recipe in
        let ingString = recipe.ingredients.joined(separator: " ").lowercased()
        return !excludes.contains { ingString.contains($0) }
      }
    }
    
    return result
  }
  
  var availableServings: [Int] {
    Set(recipes.map { $0.servings }).sorted()
  }
  
  // MARK: - Init
  init(service: RecipeServiceProtocol = RecipeService()) {
    self.service = service
  }
  
  // MARK: - Helpers
  
  func loadRecipes() async {
    isLoading = true
    errorMessage = nil
    do {
      recipes = try await service.fetchRecipes()
    } catch {
      errorMessage = error.localizedDescription
    }
    isLoading = false
  }
  
  private func parseCommaSeparated(_ input: String) -> [String] {
    input.lowercased()
      .components(separatedBy: ",")
      .map { $0.trimmingCharacters(in: .whitespaces) }
      .filter { !$0.isEmpty }
  }
  
  // MARK: - Derived UI State
  
  var hasActiveFilters: Bool {
    isVegetarianOnly
    || targetServings != nil
    || !includeIngredients.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    || !excludeIngredients.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
  
  var headerSubtitle: String {
    if !searchText.isEmpty {
      return "Searching: \"\(searchText)\""
    }
    
    if hasActiveFilters {
      return "Adjust it until it feels right."
    }
    
    return "Honey accents, quick picks, and real food."
  }
}
