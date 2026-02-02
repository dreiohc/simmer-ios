//
//  ContentView.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import SwiftUI

struct ContentView: View {
  
  // MARK: - State
  
  @StateObject private var viewModel = RecipeViewModel()
  @State private var showFilters = false
  @State private var featuredID: String?
  
  
  // MARK: - Properties
  
  private var hasActiveFilters: Bool {
    viewModel.hasActiveFilters
  }
  
  private var headerSubtitle: String {
    viewModel.headerSubtitle
  }
  
  private var featuredRecipe: Recipe? {
    guard !viewModel.recipes.isEmpty else {
      return nil
    }
    
    guard let featuredID else {
      return viewModel.recipes.first
    }
    
    return viewModel.recipes.first(where: { $0.id == featuredID }) ?? viewModel.recipes.first
  }
  
  
  // MARK: - Body
  
  var body: some View {
    NavigationStack {
      
      // CONTENT
      mainContent
        .navigationTitle("Recipes")
        .searchable(text: $viewModel.searchText, prompt: "Search recipes, ingredients...")
        .toolbar {
          ToolbarItem(placement: .navigationBarTrailing) {
            Button {
              showFilters = true
            } label: {
              filterIconView
            }
          }
        }.sheet(isPresented: $showFilters) {
          FilterView(viewModel: viewModel)
        }
        .task {
          await viewModel.loadRecipes()
        }
    } //: NAV STACK
  }
  
  // MARK: - Subviews
  
  @ViewBuilder
  private var mainContent: some View {
    if viewModel.isLoading {
      // LOADER
      loadingView
    } else if let error = viewModel.errorMessage {
      // ERROR
      errorView(error)
    } else {
      // MAIN RECIPE LIST
      recipeListView
    }
  }
  
  private var filterIconView: some View {
    ZStack(alignment: .topTrailing) {
      Image(systemName: "line.3.horizontal.decrease")
      
      if hasActiveFilters {
        Circle()
          .fill(Color.accentColor)
          .frame(width: 8, height: 8)
          .offset(x: 3, y: -3)
      }
    }
  }
  
  private var loadingView: some View {
    VStack(spacing: 12) {
      ProgressView()
      Text("Loading recipes...")
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
  
  private func errorView(_ message: String) -> some View {
    ContentUnavailableView {
      Label("Unable to Load", systemImage: "exclamationmark.triangle")
    } description: {
      Text(message)
    } actions: {
      Button("Retry") {
        Task {
          await refresh()
        }
      }
      .buttonStyle(.borderedProminent)
    }
    .refreshable {
      await refresh()
    }
  }
  
  private var emptyStateView: some View {
    Group {
      if !viewModel.searchText.isEmpty {
        ContentUnavailableView.search(text: viewModel.searchText)
      } else {
        ContentUnavailableView(
          "No Recipes Found",
          systemImage: "fork.knife.circle",
          description: Text("Try adjusting your filters.")
        )
      }
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 8)
  }
  
  private var recipeListView: some View {
    List {
      
      // HEADER
      headerView
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 6, trailing: 16))
        .listRowBackground(Color.clear)
      
      if let featuredRecipe {
        NavigationLink {
          // FEATURED DETAIL VIEW
          RecipeDetailView(recipe: featuredRecipe)
        } label: {
          // FEATURED
          featuredCardView(featuredRecipe)
        }
        .buttonStyle(.plain)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 10, trailing: 16))
        .listRowBackground(Color.clear)
      }
      
      // QUICK FILTERS
      quickFilterViews
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 2, leading: 16, bottom: 10, trailing: 16))
        .listRowBackground(Color.clear)
      
      if viewModel.filteredRecipes.isEmpty {
        // EMPTY STATE
        emptyStateView
          .listRowSeparator(.hidden)
          .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 16, trailing: 16))
          .listRowBackground(Color.clear)
      } else {
        ForEach(viewModel.filteredRecipes) { recipe in
          NavigationLink {
            //DETAIL VIEW
            RecipeDetailView(recipe: recipe)
          } label: {
            // RECIPES
            RecipeRow(recipe: recipe)
              .padding(.vertical, 2)
          }
          .listRowSeparator(.hidden)
          .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
          .listRowBackground(Color.clear)
        }
      }
      
    } //: LIST
    .listStyle(.plain)
    .scrollContentBackground(.hidden)
    .background(pageBackground)
    .refreshable {
      await refresh()
    }
    .onAppear {
      if featuredID == nil {
        featuredID = viewModel.recipes.randomElement()?.id
      }
    }
    .onChange(of: viewModel.recipes.count) { _, _ in
      if featuredID == nil {
        featuredID = viewModel.recipes.randomElement()?.id
      }
    }
  }
  
  private func featuredCardView(_ recipe: Recipe) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .top, spacing: 12) {
        VStack(alignment: .leading, spacing: 4) {
          
          // TITLE
          Text("Featured")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
          
          // RECIPE NAME
          Text(recipe.title)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(.primary)
            .lineLimit(2)
        } //: VSTACK
        
        Spacer(minLength: 0)
        
        Image(systemName: "sparkles")
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(Color.accentColor)
      } //: HSTACK
      
      // DESCRIPTION
      Text(recipe.description)
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .lineLimit(2)
      
      // BADGES
      HStack(spacing: 20) {
        if recipe.isVegetarian {
          Label(Strings.Recipe.vegetarian, systemImage: "leaf.circle")
            .foregroundStyle(.green)
            .labelStyle(.compact)
        }
        
        Label("\(recipe.servings)", systemImage: "spoon.serving")
          .labelStyle(.compact)
          .foregroundStyle(.blue)
        
        Spacer(minLength: 0)
        
        Text("Tap to cook")
          .font(.caption.weight(.semibold))
          .foregroundStyle(Color.accentColor)
      } //: HSTACK
      .font(.caption.weight(.medium))
    } //: VSTACK
    .padding(16)
    .background(featuredBackground)
    .overlay {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .strokeBorder(Color.primary.opacity(0.08))
    }
    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
  }
  
  private var quickFilterViews: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 10) {
        
        // QUICK FILTERS
        
        // VEGETARIAN
        quickFilterView(
          title: Strings.Recipe.vegetarian,
          systemImage: "leaf.circle",
          isOn: viewModel.isVegetarianOnly,
          tint: .green
        ) {
          withAnimation(.snappy) {
            viewModel.isVegetarianOnly.toggle()
          }
        }
        
        // SERVINGS
        quickFilterView(
          title: Strings.Recipe.servingsText(2),
          systemImage: "spoon.serving",
          isOn: viewModel.targetServings == 2,
          tint: .blue
        ) {
          withAnimation(.snappy) {
            viewModel.targetServings = (viewModel.targetServings == 2) ? nil : 2
          }
        }
        
        // GARLICS
        quickFilterView(
          title: "Clove it",
          systemImage: "sparkles",
          isOn: viewModel.includeIngredients.lowercased().contains("garlic"),
          tint: .accentColor
        ) {
          withAnimation(.snappy) {
            if viewModel.includeIngredients.lowercased().contains("garlic") {
              viewModel.includeIngredients = ""
            } else {
              viewModel.includeIngredients = "Garlic"
            }
          }
        }
        
        // MORE
        quickFilterView(
          title: "More",
          systemImage: "line.3.horizontal.decrease",
          tint: .accentColor
        ) {
          withAnimation(.easeInOut) {
            showFilters = true
          }
        }
      } //: HSTACK
      .padding(.vertical, 2)
    } //: SCROLL
  }
  
  private func quickFilterView(
    title: String,
    systemImage: String,
    isOn: Bool = false,
    tint: Color,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Label(title, systemImage: systemImage)
        .labelStyle(.compact)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(isOn ? .primary : .secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(quickFilterBackground(isOn: isOn, tint: tint))
        .overlay {
          Capsule()
            .strokeBorder(quickFilterBorder(isOn: isOn, tint: tint))
        }
        .clipShape(Capsule())
    } //: BUTTON
    .buttonStyle(.plain)
  }
  
  private var headerView: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(alignment: .firstTextBaseline) {
        VStack(alignment: .leading, spacing: 4) {
          
          // WELCOME TITLE
          Text("Simmer")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
          
          // WELCOME TEXT
          Text("Pick something good")
            .font(.title2)
            .fontWeight(.bold)
            .foregroundStyle(.primary)
        } //: VSTACK
        
        Spacer(minLength: 0)
        
        // RECIPE COUNT
        Text("\(viewModel.filteredRecipes.count)")
          .font(.caption.weight(.semibold))
          .foregroundStyle(.primary)
          .padding(.horizontal, 10)
          .padding(.vertical, 6)
          .background(Color.accentColor.opacity(0.16))
          .overlay {
            Capsule()
              .strokeBorder(Color.accentColor.opacity(0.22))
          }
          .clipShape(Capsule())
      } //: HSTACK
      
      // SUBTITLE
      Text(headerSubtitle)
        .font(.subheadline)
        .foregroundStyle(.secondary)
    } //: VSTACK
    .padding(.top, 4)
    .padding(.bottom, 6)
  }
  
  private var pageBackground: some View {
    LinearGradient(
      colors: [
        Color(.systemBackground),
        Color.accentColor.opacity(0.10),
        Color.accentColor.opacity(0.18)
      ],
      startPoint: .top,
      endPoint: .bottom
    )
    .background(Color.accentColor.opacity(0.08))
    .ignoresSafeArea()
  }
  
  // MARK: - Styles / Configs
  
  private func quickFilterBackground(isOn: Bool, tint: Color) -> some ShapeStyle {
    if isOn {
      return AnyShapeStyle(tint.opacity(0.18))
    }
    
    return AnyShapeStyle(.thinMaterial)
  }
  
  private func quickFilterBorder(isOn: Bool, tint: Color) -> Color {
    isOn ? tint.opacity(0.25) : Color.primary.opacity(0.10)
  }
  
  private var featuredBackground: some View {
    LinearGradient(
      colors: [
        Color.accentColor.opacity(0.26),
        Color.accentColor.opacity(0.12),
        Color(.systemBackground)
      ],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
  
  // MARK: - Helpers
  
  private func refresh() async {
    await viewModel.loadRecipes()
    
    if let featuredID, !viewModel.recipes.contains(where: { $0.id == featuredID }) {
      self.featuredID = viewModel.recipes.randomElement()?.id
    }
    
    if self.featuredID == nil {
      self.featuredID = viewModel.recipes.randomElement()?.id
    }
  }
}

#Preview {
  ContentView()
}
