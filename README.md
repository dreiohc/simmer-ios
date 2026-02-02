# Simmer  
_ReciMe iOS Take‑Home_

Simmer is a small SwiftUI recipe browser built as part of the ReciMe take‑home exercise.  
It loads recipes from a local JSON file, supports search and filtering, and presents a simple, native iOS browsing and detail experience.

The focus of this project is clarity, structure, and SwiftUI best practices rather than feature completeness.

---

## Setup

1. Open `simmer.xcodeproj` in Xcode (with the iOS 26 SDK installed).
2. Select the `simmer` scheme.
3. Run on an iOS 26+ simulator or device.

Recipe data is loaded from: simmer/Resources/recipes.json

No additional setup or dependencies are required.

---

## Architecture Overview

The app follows a lightweight **MVVM** structure with a small service layer:

- **Model**  
  `Recipe` – defines the recipe data structure.

- **Service**  
  `RecipeService` – loads and decodes recipes from a bundled JSON file.  
  Implemented behind a protocol to mirror a real API boundary.

- **ViewModel**  
  `RecipeViewModel` – owns application state and applies all search and filter logic.

- **Views**  
  SwiftUI views composed declaratively (`ContentView`, `RecipeRow`, `RecipeDetailView`, `FilterView`, etc.).

Data flows in one direction: Service → ViewModel → Views


---

## Key Design Decisions

- **Native SwiftUI patterns**  
  Used `NavigationStack`, `searchable`, sheets, pull‑to‑refresh, and previews to keep the UI idiomatic.

- **ViewModel‑driven logic**  
  All filtering and searching is centralized in the view model so views remain declarative and easy to reason about.

- **Protocol‑based service layer**  
  Even though data comes from a local file, the service is structured as if it were backed by a real API.

- **Scoped reuse**  
  Some UI elements could be further extracted into reusable components, but were intentionally kept local to avoid premature abstraction given the app’s size.

---

## Assumptions & Tradeoffs

- Ingredient include/exclude filtering uses simple string matching on comma‑separated input.  
  This keeps behavior predictable, but does not support fuzzy matching.

- All recipes are loaded into memory from a local JSON file.  
  For a larger dataset, pagination, caching, or persistence would be more appropriate.

- Recipes do not include images.  
  This was a deliberate scope choice to focus on structure, UX, and code quality.

---

## Known Limitations

- Filters and search state do not persist across app launches.
- There is no remote API integration (the service layer is structured for it, but currently reads bundled data).

---

## Requirements

- Swift
- SwiftUI
- iOS 26+
- Xcode with the iOS 26 SDK

Note: This repository includes a standard Xcode .gitignore to avoid committing build artifacts and user-specific files.
