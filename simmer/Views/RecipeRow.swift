//
//  RecipeRow.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import SwiftUI

struct RecipeRow: View {
  let recipe: Recipe
  
  // MARK: - Body
  
  var body: some View {
    HStack(alignment: .top, spacing: 12) {
      
      // LEADING ICON
      iconView
      
      VStack(alignment: .leading, spacing: 8) {
        // TITLE
        Text(recipe.title)
          .font(.headline)
          .fontWeight(.semibold)
          .foregroundStyle(.primary)
          .lineLimit(1)
        
        // DESCRIPTION
        Text(recipe.description)
          .font(.subheadline)
          .foregroundStyle(.secondary)
          .lineLimit(2)
        
        // BADGES
        HStack(spacing: 8) {
          if recipe.isVegetarian {
            vegetarianBadgeView
          }
          
          servingsBadgeView
          
          Spacer(minLength: 0)
        } //: HSTACK
        .padding(.top, 2)
      } //: VSTACK
      
      Image(systemName: "arrow.up.left.and.arrow.down.right")
        .font(.footnote.weight(.semibold))
        .foregroundStyle(Color.accent)
        .padding(.top, 4)
      
    } //: HSTACK
    .padding(14)
    .background(cardBackground)
    .overlay {
      RoundedRectangle(cornerRadius: 16, style: .continuous)
        .strokeBorder(Color.primary.opacity(0.08))
    }
    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
  }
  
  // MARK: - Subviews
  
  private var iconView: some View {
    ZStack {
      Circle()
        .fill(Color.accentColor.opacity(0.12))

      Image(systemName: recipe.isVegetarian ? "leaf.circle.fill" : "fork.knife")
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(recipe.isVegetarian ? .green : .accentColor)
    }
    .frame(width: 34, height: 34)
  }
  
  private var vegetarianBadgeView: some View {
    badgeView(
      title: Strings.Recipe.vegetarian,
      systemImage: "leaf.circle",
      tint: .green
    )
  }
  
  private var servingsBadgeView: some View {
    badgeView(
      title: "\(recipe.servings)",
      systemImage: "spoon.serving",
      tint: .blue
    )
  }
  
  private func badgeView(title: String, systemImage: String, tint: Color) -> some View {
    Label(title, systemImage: systemImage)
      .labelStyle(.compact)
      .font(.caption.weight(.medium))
      .foregroundStyle(tint)
      .padding(.horizontal, 10)
      .padding(.vertical, 6)
      .background(tint.opacity(0.10))
      .clipShape(Capsule())
  }
  
  private var cardBackground: some View {
    RoundedRectangle(cornerRadius: 16, style: .continuous)
      .fill(.thinMaterial)
      .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
  }
  
}

#Preview {
  RecipeRow(recipe: Recipe(
    id: "1",
    title: "Test Recipe",
    description: "test description. Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nulla eget ipsum vestibulum turpis facilisis commodo a ut mi. Vestibulum ante ipsum primis in faucibus orci luctus et ultrices posuere cubilia curae; Sed vestibulum tortor vitae sapien iaculis, eget viverra erat ultrices.",
    servings: 50,
    ingredients: [],
    instructions: [],
    isVegetarian: true
  ))
  .padding()
}
