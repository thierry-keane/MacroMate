//
//  FamilyViewModel.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 27/8/2025.
//
import SwiftUI
import FirebaseFirestore
import FirebaseStorage

/// ViewModel that manages all app logic related to family members and meals.
///
/// This is an ``ObservableObject`` used with SwiftUI ``@EnvironmentObject``.
/// It communicates with Firestore to persist and fetch data.
///
/// ### Overview
/// This `ObservableObject` acts as the main controller for:
/// - Fetching and modifying **family members** stored in Firestore
/// - Managing **meals**, **food planner**, and **template meals**
/// - Tracking **hydration** and **weekly calorie/macro statistics**
///
/// Used across multiple views such as ``FamilyPage``, ``Members_Planner``,
/// and ``Members_Home``.
@MainActor
class FamilyViewModel: ObservableObject { // adding members logic
    ///Stores all members
    @Published var members: [FamilyMember] = [] // all members
    /// Save all meals
    @Published var allMeals: [Meal] = [] // all meals
    
    /// save water log for each member (reset daily)
    @Published var waterIntake: [String: Int] = [:] // water intake for each member

    @Published var errorMessage:String? = nil
    @Published var isLoading:Bool = false
    @Published var todaysMeals: [Meal] = [] // today meal
    @Published var weeklyCalories: [Int] = Array(repeating: 0, count: 7) // weekly calorie
    
    private let db = Firestore.firestore()
    private let calendar = Calendar.current
    
    /// Load all members exist in firestore for an account id
    /// - Parameter accountId: The accountId to be searched
    func loadMembers(for accountId: String) async{
        self.isLoading = true
        self.errorMessage = nil
        
        do{
            let snapShot = try await db.collection("familyMembers")
            .whereField("accountId", isEqualTo: accountId)
            .getDocuments()
            
            let loaded = try snapShot.documents.compactMap{
                try $0.data(as: FamilyMember.self)
            }

            self.members = loaded
            self.isLoading = false
            
        } catch{
            self.errorMessage = "Failed to load members: \(error.localizedDescription)"
            self.isLoading = false
        }
    }
    
    /// Validate ``EditMember`` input
    /// ### parameters
    /// - firstName: Cannot be empty
    /// - lastName: Cannot be empty
    /// - height: must be between 50 - 250
    /// - weight: must be between 20 - 250
    /// - birthdate: myst be at least 5 years old and cannot be future date
    func validateMemberInput(firstName: String, lastName: String, height: String, weight: String, birthDate: Date) -> String? {
        // Name check
        if firstName.trimmingCharacters(in: .whitespaces).isEmpty ||
           lastName.trimmingCharacters(in: .whitespaces).isEmpty {
            return "First and last name cannot be empty."
        }

        // Numeric check
        guard let h = Int(height), (50...250).contains(h) else {
            return "Height must be between 50–250 cm."
        }
        guard let w = Int(weight), (20...250).contains(w) else {
            return "Weight must be between 20–250 kg."
        }

        // Birthdate check
        if birthDate > Date() {
            return "Birth date cannot be in the future."
        }
        let age = Calendar.current.dateComponents([.year], from: birthDate, to: Date()).year ?? 0
        if age < 5 {
            return "Member must be at least 5 years old."
        }

        return nil //  valid
    }
    
    /// Add new ``FamilyMember`` to ``members``
    /// ### Parameter
    /// - member: the member obj to be added
    func addMember(_ member: FamilyMember) async -> String? {
        do {
            // Firestore will assign ID automatically (no .id field set manually)
            let docRef = try await db.collection("familyMembers").addDocument(from: member)
            
            // Store in memory only (do NOT write id back to Firestore)
            var savedMember = member
            savedMember.id = docRef.documentID
            await MainActor.run { self.members.append(savedMember) }
            return docRef.documentID
        } catch {
            self.errorMessage = "Failed to add member: \(error.localizedDescription)"
            return nil
        }
    }
    
    /// Handles Member details update.
    /// - Parameters:
    ///   - member: takes in FamilyMember obj to check which member to update.
    // Update an existing member
    func updateMember(_ member: FamilyMember) async {
        guard let id = member.id else { return }  // Firestore doc ID
        self.errorMessage = nil
        do {
            try await db.collection("familyMembers").document(id).setData(from: member)
            if let index = self.members.firstIndex(where: { $0.id == id }) {
                self.members[index] = member
            }
        } catch {
            self.errorMessage = "Failed to update member: \(error.localizedDescription)"
        }
    }
    
    /// Handles member deletion with firebase
    /// - Parameter member:  takes in FamilyMember obj to check which member to delete.
    func deleteMember(_ member: FamilyMember) async {
        guard let id = member.id else { return }
        self.errorMessage = nil

        do {
            //  Delete all meals belonging to this member
            let mealsSnapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: id)
                .getDocuments()

            for doc in mealsSnapshot.documents {
                try await db.collection("meals").document(doc.documentID).delete()
            }
            print("Deleted \(mealsSnapshot.documents.count) meals for member \(id)")

            // Delete the member itself
            try await db.collection("familyMembers").document(id).delete()

            // Update local state
            await MainActor.run {
                self.members.removeAll { $0.id == id }
            }

            print("Member \(id) deleted successfully.")

        } catch {
            self.errorMessage = "Failed to delete member and their meals: \(error.localizedDescription)"
            print("\(self.errorMessage!)")
        }
    }
    
    ///Handles adding food to Planner and saves it to Firebase
    /// ### Parameters
    /// - member: ``FamilyMember`` obj to add food
    /// - mealType: ``MealType`` which meal type to add food (Breakfast, Lunch, Dinner).
    /// - "date": when the foods is add
    /// - food: Which ``FoodItem`` to be added
    /// - portion: portion multiplier for the food item
    func addFoodToPlanner(for member: FamilyMember, mealType: MealType, date: Date, food: FoodItem, portion: Double) async {
        
        // Format date as day key (so all meals on same day group together)
        let dayKey = DateFormatter.localizedString(from: date, dateStyle: .short, timeStyle: .none)
        
        do {
            // Query existing meal for same day and type
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: member.id ?? "")
                .whereField("dateKey", isEqualTo: dayKey)
                .whereField("mealType", isEqualTo: mealType.rawValue)
                .getDocuments()
            
            // Scale food by portion (since food macros are per 100g)
            let scaledFood: [String: Any] = [
                "foodName": food.foodName as String,
                "kcal": Int(Double(food.kcal) * portion / 100.0) as Int,
                "protein": Int(Double(food.protein) * portion / 100.0) as Int,
                "fat": Int(Double(food.fat) * portion / 100.0) as Int,
                "fibre": Int(Double(food.fibre) * portion / 100.0) as Int,
                "carbs": Int(Double(food.carbs) * portion / 100.0) as Int,
                "portion": portion as Double,
                "imageURL": food.imageURL ?? "" as String
            ] as [String : Any]
            
            if let doc = snapshot.documents.first {
                //  Existing meal found → append food
                var foods = doc.data()["foods"] as? [[String: Any]] ?? []
                foods.append(scaledFood)
                
                try await db.collection("meals").document(doc.documentID).updateData(["foods": foods])
            } else {
                // Create new meal document
                let newMeal: [String: Any] = [
                    "memberId": member.id ?? "",
                    "mealType": mealType.rawValue,
                    "date": Timestamp(date: date),
                    "dateKey": dayKey,
                    "foods": [scaledFood],
                    "isTemplate": false
                ]
                try await db.collection("meals").addDocument(data: newMeal)
            }
        } catch {
            print("Failed to add food to planner:", error.localizedDescription)
        }
    }
    
    ///Handles removing food from planner logic and remove from firebase too
    ///
    ///### Parameters
    ///- member: which members to delete
    ///- mealType: which ``MealType`` to delete (Breakfast, Lunch, & Dinner)
    ///- date:
    ///- food: which ``FoodItem`` to be removed
    func removeFoodFromPlanner(for member: FamilyMember, mealType: MealType, date: Date, food: FoodItem) async {
        let dayKey = DateFormatter.localizedString(from: date, dateStyle: .short, timeStyle: .none)

        do {
            // Find the correct planner meal (same member, date, and type)
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: member.id ?? "")
                .whereField("dateKey", isEqualTo: dayKey)
                .whereField("mealType", isEqualTo: mealType.rawValue)
                .getDocuments()

            guard let doc = snapshot.documents.first else {
                print("No meal found for \(mealType.rawValue) on \(dayKey)")
                return
            }

            // Get foods array and filter out the one we’re deleting
            var foods = doc.data()["foods"] as? [[String: Any]] ?? []
            foods.removeAll { item in
                (item["foodName"] as? String ?? "") == food.foodName
            }

            if foods.isEmpty {
                // If no foods remain, delete the whole meal
                try await db.collection("meals").document(doc.documentID).delete()
                print("Deleted empty meal document.")
            } else {
                // Otherwise just update the foods list
                try await db.collection("meals").document(doc.documentID).updateData(["foods": foods])
                print("Removed \(food.foodName) from \(mealType.rawValue)")
            }

        } catch {
            print("Failed to remove food:", error.localizedDescription)
        }
    }
    
    
    /// Handles saving template meal to firebase
    /// ### Parameters
    /// - member: ``FamilyMember`` obj to add food
    /// - mealName
    /// - selectedFoods: an array of ``FoodItem`` inside the meal
    /// - portions: a dictionary of the food and the portion multiplier
    func saveMeal(for member: FamilyMember, mealName: String, selectedFoods: [FoodItem], portions: [UUID: Double]) async -> Bool {
        do {

            let foodsArray: [[String: Any]] = selectedFoods.map { food in
                let portion = portions[food.id] ?? 100.0
                let kcal = Int(Double(food.kcal) * portion / 100.0)
                let protein = Int(Double(food.protein) * portion / 100.0)
                let fat = Int(Double(food.fat) * portion / 100.0)
                let fibre = Int(Double(food.fibre) * portion / 100.0)
                let carbs = Int(Double(food.carbs) * portion / 100.0)

                return [
                   "foodName": food.foodName,
                   "kcal": kcal,
                   "protein": protein,
                   "fat": fat,
                   "fibre": fibre,
                   "carbs": carbs,
                   "portion": portion,
                   "imageURL": food.imageURL ?? ""
                ]
            }

            let mealData: [String: Any] = [
                "memberId": member.id ?? "",
                "name": mealName,
                "foods": foodsArray,
                "isTemplate": true,
                "totalCalories": selectedFoods.reduce(0) { $0 + Int(Double($1.kcal) * (portions[$1.id] ?? 100) / 100) },
                "totalProtein": selectedFoods.reduce(0) { $0 + Int(Double($1.protein) * (portions[$1.id] ?? 100) / 100) },
                "createdAt": Timestamp(date: Date())
            ]

            try await db.collection("meals").addDocument(data: mealData)
            return true
        } catch {
            errorMessage = "Failed to save meal: \(error.localizedDescription)"
            return false
        }
    }
    
    /// Fetch meals for given member and date from firebase
    ///
    /// ### Parameters
    /// - memberID
    /// - date
    ///
    /// ### Returns
    /// An array of ``Meal`` objects representing all meals logged by the member on the given date.
    func fetchMeals(for memberId: String, on date: Date) async -> [Meal] {
        let dayKey = DateFormatter.localizedString(from: date, dateStyle: .short, timeStyle: .none)

        do {
            // Query meals that match member ID and specific date
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: memberId)
                .whereField("dateKey", isEqualTo: dayKey)
                .getDocuments()
            
            // Convert documents into Meal objects
            let meals: [Meal] = snapshot.documents.compactMap { doc in
                guard
                    let mealTypeRaw = doc.data()["mealType"] as? String,
                    let mealType = MealType(rawValue: mealTypeRaw),
                    let foodsArray = doc.data()["foods"] as? [[String: Any]]
                else { return nil }
                
                // Map Firestore food dictionaries into FoodItem models
                let foods = foodsArray.compactMap { foodDict -> FoodItem? in
                    guard let name = foodDict["foodName"] as? String else { return nil }
                    return FoodItem(
                        foodName: name,
                        kcal: foodDict["kcal"] as? Int ?? 0,
                        protein: foodDict["protein"] as? Int ?? 0,
                        fat: foodDict["fat"] as? Int ?? 0,
                        fibre: foodDict["fibre"] as? Int ?? 0,
                        carbs: foodDict["carbs"] as? Int ?? 0,
                        imageURL: foodDict["imageURL"] as? String
                    )
                }
                
                return Meal(
                    memberId: memberId,
                    name: doc.data()["name"] as? String,
                    mealType: mealType,
                    foods: foods,
                    date: (doc.data()["date"] as? Timestamp)?.dateValue()
                )
            }
            return meals
        } catch {
            print("Failed to fetch meals:", error.localizedDescription)
            return []
        }
    }
    
    /// Fetches all **template meals** for a specific member from Firestore.
    /// ### Parameters
    /// - memberId: The unique identifier of the member whose template meals should be loaded.
    ///
    /// ### Returns
    /// An array of ``Meal`` objects, each containing a list of ``FoodItem``s stored in Firestore.
    ///
    /// ### Discussion
    /// This function queries the `"meals"` collection where:
    /// - `memberId` matches the provided ID
    /// - `isTemplate` is `true`
    ///
    func fetchAllMeals(for memberId: String) async -> [Meal] {
        do {
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: memberId)
                .whereField("isTemplate", isEqualTo: true)
                .getDocuments()

            return snapshot.documents.compactMap { doc in
                let data = doc.data()
                let foodsData = data["foods"] as? [[String: Any]] ?? []
                let foods = foodsData.compactMap { item -> FoodItem? in
                    FoodItem(
                        foodName: item["foodName"] as? String ?? "",
                        kcal: item["kcal"] as? Int ?? 0,
                        protein: item["protein"] as? Int ?? 0,
                        fat: item["fat"] as? Int ?? 0,
                        fibre: item["fibre"] as? Int ?? 0,
                        carbs: item["carbs"] as? Int ?? 0,
                        imageURL: item["imageURL"] as? String
                    )
                }

                return Meal(
                    memberId: data["memberId"] as? String ?? "",
                    name: data["name"] as? String ?? "",
                    mealType: .breakfast, // template has no type
                    foods: foods,
                    date: (data["createdAt"] as? Timestamp)?.dateValue()
                )
            }
        } catch {
            print("Fetch failed:", error.localizedDescription)
            return []
        }
    }
    
    /// Refreshes all template meals for a given member.
    ///
    /// This method fetches the latest meal data from Firestore **off the main actor**
    /// to prevent blocking the UI, then updates the `allMeals` property safely
    /// on the main thread.
    ///
    /// ### Parameters
    /// - memberId: The unique ID of the member whose template meals should be refreshed.
    func refreshMeals(for memberId: String) async {
        // Run Firestore work OFF the main actor
        let fetch = fetchAllMeals  // avoid capturing self
        let newMeals = await Task.detached(priority: .background) {
            await fetch(memberId)
        }.value

        // Then update SwiftUI state safely
        await MainActor.run {
            self.allMeals = newMeals
        }
    }

    /// Deletes a saved **template meal** for a specific member from Firestore.
    ///
    /// This function removes the matching meal document from the "meals" collection,
    /// identified by its memberId, name, and isTemplate flag.
    /// After deletion, it also removes the meal locally from ``allMeals``
    /// to keep the UI in sync with Firestore.
    ///
    /// ### Parameters
    /// - meal: The ``Meal`` object to be deleted.
    func deleteMeal(_ meal: Meal) async {
        guard let memberId = meal.memberId else { return }

        do {
            // Query for matching meal by member + name (and isTemplate)
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: memberId)
                .whereField("name", isEqualTo: meal.name ?? "")
                .whereField("isTemplate", isEqualTo: true)
                .getDocuments()

            if let doc = snapshot.documents.first {
                try await db.collection("meals").document(doc.documentID).delete()
                print("Meal deleted from Firestore: \(meal.name ?? "")")
            } else {
                print("No matching meal found in Firestore for deletion")
            }

            // Update UI immediately
            allMeals.removeAll { $0.name == meal.name && $0.memberId == memberId }

        } catch {
            print("Failed to delete meal:", error.localizedDescription)
        }
    }
    
    /// Handles adding template meal to planner
    ///
    /// ### Parameter
    /// - member: ``FamilyMember``
    /// - mealType: ``MealType``
    /// - "date"
    /// - templateMeal: ``Meal``
    ///
    /// ### Discussion
    ///  when adding template meal to planner it merge it with existing food, so previous food doesn't get overlapped
    func addTemplateMealToPlanner(for member: FamilyMember, mealType: MealType, date: Date, templateMeal: Meal) async {
        let dayKey = DateFormatter.localizedString(from: date, dateStyle: .short, timeStyle: .none)

        do {
            // Find existing planner meal
            let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: member.id ?? "")
                .whereField("dateKey", isEqualTo: dayKey)
                .whereField("mealType", isEqualTo: mealType.rawValue)
                .getDocuments()

            let templateFoods = templateMeal.foods.map { food in
                [
                    "foodName": food.foodName,
                    "kcal": food.kcal,
                    "protein": food.protein,
                    "fat": food.fat,
                    "fibre": food.fibre,
                    "carbs": food.carbs,
                    "portion": 100.0,
                    "imageURL": food.imageURL ?? ""
                ]
            }

            if let doc = snapshot.documents.first {
                //  Merge with existing foods
                var existingFoods = doc.data()["foods"] as? [[String: Any]] ?? []
                existingFoods.append(contentsOf: templateFoods)
                try await db.collection("meals").document(doc.documentID).updateData(["foods": existingFoods])
                print("Merged template foods into existing \(mealType.rawValue) meal.")
            } else {
                // Create new meal
                let newMeal: [String: Any] = [
                    "memberId": member.id ?? "",
                    "mealType": mealType.rawValue,
                    "date": Timestamp(date: date),
                    "dateKey": dayKey,
                    "foods": templateFoods,
                    "isTemplate": false
                ]
                try await db.collection("meals").addDocument(data: newMeal)
                print("Created new meal with template foods.")
            }
        } catch {
            print("Failed to add template meal:", error.localizedDescription)
        }
    }

    //// load today meals from firestore for given member id
    ///
    ///### Parameter
    ///- memberID
    ///
    ///sets ``todaysMeals`` to founded meal, will be used for calorie and macros counting in ``Members_Home``
    func loadTodaysMeals(for memberId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        // Get the start of the current day (e.g., 00:00)
        let today = calendar.startOfDay(for: Date())
        
        //fetch meals
        todaysMeals = await fetchMeals(for: memberId, on: today)
    }
    
    /// Loads weekly calorie totals (Monday–Sunday) for a given member.
    ///
    /// Fetches all meal documents for the current week and sums up
    /// their total calories (`kcal`) per day. The resulting array of
    /// seven values is stored in ``weeklyCalories``.
    ///
    /// ### Parameters
    /// - memberId: The member’s unique ID used to filter Firestore meal documents.
    ///
    /// ### Discussion
    /// This method calculates the week’s start (Monday) and iterates day by day,
    /// performing a separate Firestore query for each date key.
    /// The UI automatically reacts when ``weeklyCalories`` updates.
    ///
    func loadWeeklyCalories(for memberId: String) async {
        // start loading
        isLoading = true
        defer { isLoading = false }
        
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // set first day to Monday
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        var totals = Array(repeating: 0, count: 7)
        //loop through the day of the week
        for offset in 0..<7 {
            // Calculate and convert the date for each day in the week
            let day = calendar.date(byAdding: .day, value: offset, to: weekStart)!
            let dayKey = DateFormatter.localizedString(from: day, dateStyle: .short, timeStyle: .none)

            do { // fetch meals
                let snapshot = try await db.collection("meals")
                .whereField("memberId", isEqualTo: memberId)
                .whereField("dateKey", isEqualTo: dayKey)
                .getDocuments()

                var totalForDay = 0
                // loop through each meals in document
                for doc in snapshot.documents {
                    // extract food array for each meals
                    let foods = doc.data()["foods"] as? [[String: Any]] ?? []
                    // count total kcal
                    for food in foods {
                        totalForDay += food["kcal"] as? Int ?? 0
                    }
                }
                totals[offset] = totalForDay
            } catch {
            print("Failed to fetch day \(offset):", error.localizedDescription)
            }
        }
        //update weekly calories
        weeklyCalories = totals
    }
    
    /// Loads weekly total macros (protein, carbs, fat, fibre) for a given member.
    ///
    /// This function iterates through each day of the current week (Monday–Sunday)
    /// and aggregates the total macronutrients from all meal documents found in Firestore.
    ///
    /// ### Parameters
    /// - memberId: The member’s unique ID used to filter Firestore meal documents.
    ///
    /// ### Returns
    /// A tuple containing the total values for:
    /// - `protein` (grams)
    /// - `carbs` (grams)
    /// - `fat` (grams)
    /// - `fibre` (grams)
    func loadWeeklyMacros(for memberId: String) async -> (protein: Int, carbs: Int, fat: Int, fibre: Int) {
        
        // set calendar first day monday
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // Monday
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        
        // initialize total macros
        var totals = (protein: 0, carbs: 0, fat: 0, fibre: 0)
        
        for offset in 0..<7 {
            let day = calendar.date(byAdding: .day, value: offset, to: weekStart)!
            let dayKey = DateFormatter.localizedString(from: day, dateStyle: .short, timeStyle: .none)
            
            do {
                let snapshot = try await db.collection("meals")
                    .whereField("memberId", isEqualTo: memberId)
                    .whereField("dateKey", isEqualTo: dayKey)
                    .getDocuments()
                
                for doc in snapshot.documents {
                    let foods = doc.data()["foods"] as? [[String: Any]] ?? []
                    for f in foods {
                        totals.protein += f["protein"] as? Int ?? 0
                        totals.carbs   += f["carbs"] as? Int ?? 0
                        totals.fat     += f["fat"] as? Int ?? 0
                        totals.fibre   += f["fibre"] as? Int ?? 0
                    }
                }
            } catch {
                print("Weekly macro fetch failed:", error.localizedDescription)
            }
        }
        
        return totals
    }
    
    /// Handles incrementing incrementing water log
    ///
    /// ### Parameter
    /// - member; ``FamilyMember``
    ///
    /// increment ``waterIntake``
    func incrementWater(for member: FamilyMember) {
        guard let id = member.id else { return }
        waterIntake[id, default: 0] += 1
        if waterIntake[id]! > 10 {   // cap at 10
            waterIntake[id] = 10
        }
    }
    
    /// Handles decrementing incrementing water log
    ///
    /// ### Parameter
    /// - member; ``FamilyMember``
    ///
    /// decrement ``waterIntake`
    func decrementWater(for member: FamilyMember) {
        guard let id = member.id else { return }
        waterIntake[id, default: 0] = max(0, (waterIntake[id] ?? 0) - 1)
    }

    /// Reset water log  ``waterIntake`` daily
    ///
    /// Check if day changed, if yes change all member water log
    func resetHydrationIfNeeded() {
        let defaults = UserDefaults.standard
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Retrieve last reset date
        let lastReset = defaults.object(forKey: "lastHydrationReset") as? Date ?? .distantPast
        
        // If it's a new day, reset all members' hydration
        if !calendar.isDate(today, inSameDayAs: lastReset) {
            for member in members {
                if let id = member.id {
                    waterIntake[id] = 0
                }
            }
            defaults.set(today, forKey: "lastHydrationReset")
            print("Hydration reset for new day \(today)")
        }
    }
    
    /// Retrieves all saved meals for a given member from local memory.
    ///
    /// This function filters the in-memory array ``allMeals`` and returns
    /// only the meals that belong to the specified member ID.
    ///
    /// ### Parameters
    /// - memberId: The unique identifier of the member whose meals should be retrieved.
    ///
    /// ### Returns
    /// An array of ``Meal`` objects belonging to the provided member.
    func getMeals(for memberId: String) -> [Meal] {
        // Later: fetch from Firestore
        return allMeals.filter { $0.memberId == memberId }
    }
    
    /// Uploads a member’s profile image to Firestore as a Base64-encoded string.
    ///
    /// This method converts the given UIImage into compressed JPEG data,
    /// encodes it in Base64, and updates the corresponding Firestore document
    /// under the ``familyMembers`` collection.
    ///
    /// ### Parameters
    /// - image: The UIImage to be uploaded.
    /// - memberId: The Firestore document ID for the member whose image is being updated.
    ///
    /// ### Discussion
    /// This lightweight approach stores image data directly as a Base64 string inside Firestore,
    /// which simplifies retrieval for small profile photos.
    /// Larger images are usually better handled through Firebase Storage instead.
    ///
    func uploadMemberImageAsBase64(_ image: UIImage, for memberId: String) async {
        guard let imageData = image.jpegData(compressionQuality: 0.3) else { return }
        let base64String = imageData.base64EncodedString()
        
        do {
            try await db.collection("familyMembers").document(memberId).updateData([
                "imageBase64": base64String
            ])
            print("Image saved as Base64 in Firestore.")
        } catch {
            print("Failed to save Base64 image:", error.localizedDescription)
        }
    }
}



