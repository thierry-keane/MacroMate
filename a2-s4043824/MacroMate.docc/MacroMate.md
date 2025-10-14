# ``a2_s4043824``

@Metadata {
   @Title("MacroMate – Family Nutrition Tracker")
   @PageKind(symbol: "overview")
   @TechnologyRoot
}

Welcome to **MacroMate**, your all-in-one family nutrition and calorie-tracking app.


## Overview
This documentation provides a structured overview of the app’s architecture, models, view models, and SwiftUI views.

**MacroMate** helps families manage health and nutrition by tracking meals, calories, macros, and hydration.  
The app combines **Firebase**, **SwiftData**, and **SwiftUI** to deliver a fast, modern, and data-synced experience.

-  Track multiple family members.
-  Log meals and macros from OpenFoodFacts.
-  Build meal templates for reuse.
-  Monitor daily hydration levels.
-  View weekly summaries and calorie trends.

---

##  Modules

| Module | Description |
|--------|-------------|
| ``FamilyViewModel`` | Handles Firebase Firestore integration for members, meals, and hydration. |
| ``FoodViewModel`` | Fetches and caches food data from the OpenFoodFacts API. |
| ``RecipeViewModel`` | Loads and stores recipe data using SwiftData and MealDB API. |
| ``AuthViewModel`` | Manages user authentication with Firebase Auth. |
| ``Members_Home`` | Displays the main nutrition summary dashboard for a selected family member. |
| ``Members_Planner`` | Allows meal logging and food tracking for selected dates. |

---

##  Getting Started

1. Launch the app → shows ``LandingView`` splash screen.
2. Log in via ``LoginView`` using Firebase credentials.
3. Add family members via ``EditMember``.
4. Start tracking meals, macros, and hydration!

---

##  Architecture

MacroMate follows **MVVM (Model–View–ViewModel)** using:
- **Firebase Firestore** for cloud storage  
- **SwiftData** for local caching  
- **SwiftUI** for reactive UI  
- **DocC** for documentation

---

## Topics

### Services
- ``FoodService``
- ``RecipeService``

### View Model
- ``FamilyViewModel``
- ``RecipeViewModel``
- ``FoodViewModel``
- ``AuthViewModel``

### Views
- ``LandingView``
- ``LoginView``
- ``SignUpView``
- ``ResetPasswordView``
- ``FamilyPage``
- ``MainTabView``
- ``Members_Home``
- ``MembersDailyView``
- ``MembersWeeklyView``
- ``Members_Food``
- ``Members_Planner``
- ``MembersPlannerHeader``
- ``FoodListView``
- ``FoodSelectionView``
- ``Food_Details``
- ``RecipeDetailsView``
- ``MealDetailsView``
- ``RecipeListView``
- ``MealListView``
- ``Profile``
- ``EditMember``
- ``AddMealView``

### Components
- ``CalorieSummaryCard``
- ``CircularProgressView``
- ``ConfirmButton``
- ``FoodRow``
- ``ImagePicker``
- ``MacroCard``
- ``MacroGridView``
- ``MacroRingView``
- ``MealSection``
- ``MemberFormSection``
- ``MemberPhotoSection``
- ``RecipeCard``
- ``SearchBar``
- ``TabSelector``
- ``WaterTrackerCard``
- ``WeeklyBarChart``
- ``WeeklySummaryCard``

### Main App
- ``a2_s4043824App``

