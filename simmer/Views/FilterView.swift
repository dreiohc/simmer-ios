//
//  FilterView.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import SwiftUI

struct FilterView: View {
  @ObservedObject var viewModel: RecipeViewModel
  @Environment(\.dismiss) var dismiss
  
  // MARK: - Body
  
  var body: some View {
    NavigationStack {
      Form {
        
        // DIET
        Section(header: Text("Diet")) {
          Toggle("Vegetarian Only", isOn: $viewModel.isVegetarianOnly)
            .tint(.green)
        }
        
        // SERVINGS
        Section(header: Text("Servings")) {
          Picker("Number of Servings", selection: $viewModel.targetServings) {
            Text("Any").tag(Int?.none)
            ForEach(viewModel.availableServings, id: \.self) { serving in
              Text(Strings.Recipe.servingsText(serving)).tag(Int?.some(serving))
            }
          }
        }
        
        // INCLUSIONS
        Section {
          TextField("E.g. Garlic, Onion", text: $viewModel.includeIngredients)
            .textInputAutocapitalization(.never)
        } header: {
          Text("Include")
        } footer: {
          Text("Recipes must contain all of these.")
        }
        
        // EXCLUSIONS
        Section {
          TextField("E.g. Nuts, Dairy", text: $viewModel.excludeIngredients)
            .textInputAutocapitalization(.never)
        } header: {
          Text("Exclude")
        } footer: {
          Text("Recipes must contain none of these.")
        }
        
        // RESET
        Section {
          Button {
            resetFilters()
          } label: {
            Text("Reset Filters")
              .foregroundStyle(.red)
          }
        }
      } //: FORM
      .navigationTitle("Filters")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Reset") {
            resetFilters()
          }
        }
        
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") {
            dismiss()
          }
          .bold()
        }
      }
    } //: NAV STACK
  }
  
  // MARK: - Helpers
  
  private func resetFilters() {
    withAnimation {
      viewModel.isVegetarianOnly = false
      viewModel.targetServings = nil
      viewModel.includeIngredients = ""
      viewModel.excludeIngredients = ""
    }
  }
}

#Preview {
  FilterView(viewModel: RecipeViewModel())
}
