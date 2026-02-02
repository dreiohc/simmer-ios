//
//  RecipeDetailView.swift
//  simmer
//
//  Created by Myron Dulay on 2/1/26.
//

import SwiftUI

struct RecipeDetailView: View {
  let recipe: Recipe
  
  // MARK: - Body
  
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        // HEADER
        HeaderView
        
        // INGREDIENTS
        sectionCard(
          title: "Ingredients",
          systemImage: "basket.fill"
        ) {
          VStack(alignment: .leading, spacing: 10) {
            ForEach(recipe.ingredients, id: \.self) { ingredient in
              HStack(alignment: .top, spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundStyle(Color.accentColor)
                  .padding(.top, 2)
                
                Text(ingredient)
                  .foregroundStyle(.primary)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
            }
          }
        }
        
        // STEPS
        sectionCard(
          title: "Steps",
          systemImage: "list.bullet.rectangle.portrait.fill"
        ) {
          VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, instruction in
              HStack(alignment: .top, spacing: 12) {
                stepNumber(index + 1)
                
                Text(instruction)
                  .foregroundStyle(.primary)
                  .fixedSize(horizontal: false, vertical: true)
              }
              .frame(maxWidth: .infinity, alignment: .leading)
            }
          }
        }
        
      } //: VSTACK
      .padding(16)
    } //: SCROLL
    .background(pageBackground)
    .navigationBarTitleDisplayMode(.inline)
  }
  
  // MARK: - Subviews
  
  private var HeaderView: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .top, spacing: 12) {
        VStack(alignment: .leading, spacing: 6) {
          // RECIPE
          Text(recipe.title)
            .font(.title)
            .fontWeight(.bold)
            .foregroundStyle(.primary)
            .lineLimit(3)
          
          // DESCRIPTION
          Text(recipe.description)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        
        Spacer(minLength: 0)
        
        recipeIcon
      } //: HSTACK
      
      HStack(spacing: 10) {
        if recipe.isVegetarian {
          
          // VEGETARIAN BADGE
          headerBadgeView(
            title: Strings.Recipe.vegetarian,
            systemImage: "leaf.circle",
            tint: .green
          )
        }
        
        // SERVINGS BADGE
        headerBadgeView(
          title: Strings.Recipe.servingsText(recipe.servings),
          systemImage: "spoon.serving",
          tint: .blue
        )
        
        Spacer(minLength: 0)
      } //: HSTACK
    } //: VSTACK
    .padding(16)
    .background(headerBackground)
    .overlay {
      RoundedRectangle(cornerRadius: 22, style: .continuous)
        .strokeBorder(Color.primary.opacity(0.10))
    }
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
  }
  
  private var recipeIcon: some View {
    Image(systemName: recipe.isVegetarian ? "leaf.fill" : "fork.knife")
      .font(.system(size: 14, weight: .semibold))
      .foregroundStyle(.primary)
      .frame(width: 34, height: 34)
      .background(.thinMaterial)
      .overlay {
        Circle()
          .strokeBorder(Color.primary.opacity(0.10))
      }
      .clipShape(Circle())
  }
  
  private func sectionCard<Content: View>(
    title: String,
    systemImage: String,
    @ViewBuilder content: () -> Content
  ) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 10) {
        Image(systemName: systemImage)
          .font(.subheadline.weight(.semibold))
          .foregroundStyle(Color.accentColor)
        
        Text(title)
          .font(.headline)
          .fontWeight(.semibold)
          .foregroundStyle(.primary)
        
        Spacer(minLength: 0)
      } //: HSTACK
      
      content()
      
    } //: VSTACK
    .padding(16)
    .background(.thinMaterial)
    .overlay {
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .strokeBorder(Color.primary.opacity(0.08))
    }
    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
  }
  
  private func headerBadgeView(title: String, systemImage: String, tint: Color) -> some View {
    Label(title, systemImage: systemImage)
      .labelStyle(.compact)
      .font(.caption.weight(.semibold))
      .foregroundStyle(tint)
      .padding(.horizontal, 12)
      .padding(.vertical, 7)
      .background(tint.opacity(0.12))
      .clipShape(Capsule())
  }
  
  private func stepNumber(_ number: Int) -> some View {
    Text("\(number)")
      .font(.footnote.weight(.semibold))
      .foregroundStyle(Color.accentColor)
      .frame(width: 28, height: 28)
      .background(Color.accentColor.opacity(0.14))
      .overlay {
        Circle()
          .strokeBorder(Color.accentColor.opacity(0.18), lineWidth: 1)
      }
      .clipShape(Circle())
  }
  
  // MARK: - BG STYLES
  
  private var headerBackground: some View {
    LinearGradient(
      colors: [
        Color.accentColor.opacity(0.20),
        Color.accentColor.opacity(0.10),
        Color(.systemBackground)
      ],
      startPoint: .topLeading,
      endPoint: .bottomTrailing
    )
  }
  
  private var pageBackground: some View {
    LinearGradient(
      colors: [
        Color(.systemBackground),
        Color.accentColor.opacity(0.08),
        Color.accentColor.opacity(0.16)
      ],
      startPoint: .top,
      endPoint: .bottom
    )
    .background(Color.accentColor.opacity(0.07))
    .ignoresSafeArea()
  }
}

#Preview {
  NavigationStack {
    RecipeDetailView(recipe: Recipe(
      id: "1",
      title: "Pancakes",
      description: "Delicious pancakes",
      servings: 2,
      ingredients: ["Flour", "Milk"],
      instructions: ["Mix", "Cook"],
      isVegetarian: true
    ))
  }
}
