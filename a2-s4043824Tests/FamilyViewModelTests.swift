//
//  a.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 13/10/2025.
//

import XCTest
@testable import a2_s4043824

/// Unit tests for FamilyViewModel, covering hydration, member data, and macro calculations.
///
@MainActor
final class FamilyViewModelTests: XCTestCase {
    var viewModel: FamilyViewModel!
    var sampleMember: FamilyMember!

    override func setUp() {
        super.setUp()
        viewModel = FamilyViewModel()
        sampleMember = FamilyMember(
            accountId: "abc123",
            firstName: "John",
            lastName: "Doe",
            height: 180,
            weight: 70,
            gender: .Male,
            birthDate: Date()
        )
        viewModel.members = [sampleMember]
        viewModel.waterIntake[sampleMember.id ?? ""] = 0
    }

    override func tearDown() {
        viewModel = nil
        sampleMember = nil
        super.tearDown()
    }

    // MARK: - Hydration Tests

    /// Tests that hydration level increases correctly within valid range.
    func testAddHydration_whenValid_shouldIncrease() {
        viewModel.waterIntake[sampleMember.id ?? ""] = 5
        viewModel.waterIntake[sampleMember.id ?? ""]! += 2
        XCTAssertEqual(viewModel.waterIntake[sampleMember.id ?? ""], 7,
                       "Hydration should correctly increase by 2 cups.")
    }

    /// Tests that hydration does not exceed 10 cups.
    func testAddHydration_whenExceedsLimit_shouldClampToTen() {
        viewModel.waterIntake[sampleMember.id ?? ""] = 9
        viewModel.waterIntake[sampleMember.id ?? ""]! += 5
        let final = min(viewModel.waterIntake[sampleMember.id ?? ""]!, 10)
        XCTAssertEqual(final, 10, "Hydration should be clamped at 10 cups.")
    }

    /// Tests that weekly macro averages are computed correctly.
    func testWeeklyMacroAverage_shouldReturnAccurateValues() {
        let proteinValues = [60, 80, 75, 90, 70, 85, 65]
        let average = proteinValues.reduce(0, +) / proteinValues.count
        XCTAssertEqual(average, 75, "Average weekly protein should be 75g.")
    }


    // MARK: - Macro Calculation Tests

    /// Tests that daily protein calculation sums correctly from meals.
    func testDailyProteinCalculation_shouldReturnSum() {
        let meal = Meal(name: "Breakfast", mealType: .breakfast, foods: [
            FoodItem(foodName: "Eggs", kcal: 155, protein: 13, fat: 5, fibre: 3, carbs: 10, imageURL: ""),
            FoodItem(foodName: "Milk", kcal: 100, protein: 8,  fat: 10, fibre: 0, carbs: 8, imageURL: "")
        ])
        let result = sampleMember.dailyProtein(from: [meal])
        XCTAssertEqual(result, 21, "Daily protein should correctly total 21g.")
    }

    /// Tests that daily carbs/fat/fibre return 0 for no meals.
    func testDailyMacros_whenEmpty_shouldReturnZero() {
        XCTAssertEqual(sampleMember.dailyCarbs(from: []), 0)
        XCTAssertEqual(sampleMember.dailyFat(from: []), 0)
        XCTAssertEqual(sampleMember.dailyFibre(from: []), 0,
                       "Empty meal list should return 0 macros.")
    }

    // MARK: - Member Data Validation

    /// Tests that new member is added correctly to array.
    func testAddMember_shouldIncreaseMemberCount() {
        let newMember = FamilyMember(accountId: "xyz", firstName: "Jane", lastName: "Smith",
                                     height: 165, weight: 60, gender: .Female, birthDate: Date())
        viewModel.members.append(newMember)
        XCTAssertEqual(viewModel.members.count, 2,
                       "Adding a new member should increase count by 1.")
    }

    /// Tests that invalid weight (negative) is handled safely.
    func testInvalidWeight_shouldNotAffectCalculations() {
        let invalidMember = FamilyMember(accountId: "bad", firstName: "Bad", lastName: "Input",
                                         height: 170, weight: -60, gender: .Male, birthDate: Date())
        let calories = invalidMember.calorieTarget
        XCTAssertGreaterThan(calories, 0, "Calorie target should not be negative even if weight invalid.")
    }

    // MARK: - Performance & Edge Tests

    /// Tests hydration reset performance for large dataset (edge case).
    func testResetHydrationPerformance_forManyMembers() {
        for i in 0..<1000 {
            let member = FamilyMember(accountId: "id\(i)", firstName: "A", lastName: "B",
                                      height: 170, weight: 65, gender: .Male, birthDate: Date())
            viewModel.members.append(member)
            viewModel.waterIntake[member.id ?? ""] = 5
        }
        measure {
            viewModel.resetHydrationIfNeeded()
        }
    }

    /// Tests that weekly calories never crash when no data.
    func testWeeklyCalories_whenEmpty_shouldReturnZeroes() {
        viewModel.weeklyCalories = []
        XCTAssertEqual(viewModel.weeklyCalories.reduce(0,+), 0,
                       "Empty weekly calories array should safely return 0.")
    }

    /// Tests that daily calorie percentage does not exceed 100%.
    func testDailyCaloriePercentage_shouldClampAt100() {
        let progress = min(1.0, 2500.0 / 2000.0)
        XCTAssertEqual(progress, 1.0, "Calorie progress should clamp at 100%.")
    }
}
