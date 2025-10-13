//
//  DailySummaryWidget.swift
//  a2-s4043824
//
//  Created by Thierry Keane on 14/10/2025.
//

import WidgetKit
import SwiftUI

// MARK: - Daily Summary Widget
/// A widget that displays the user's **daily calorie and hydration summary**.
/// It provides a quick overview of progress towards the user's daily health goals.
///
/// The widget shows:
/// - Calorie progress using a circular progress bar.
/// - Hydration progress using a bar-style `ProgressView`.
///
/// > Note: Currently displays sample data for demonstration purposes.
///   In a production app, this data would sync with Firestore or UserDefaults.
struct DailySummaryWidget: Widget {
    let kind: String = "DailySummaryWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailySummaryProvider()) { entry in
            DailySummaryWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Daily Summary")
        .description("View today’s calorie and hydration progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Entry
/// Represents the data snapshot shown in the widget.
///
/// Each entry contains calorie progress, hydration level, and the date it was created.
/// These entries are rendered by the widget’s timeline provider.
struct DailySummaryEntry: TimelineEntry {
    let date: Date
    let calories: Int
    let goal: Int
    let hydration: Int
}

// MARK: - Provider
/// Supplies the timeline data for the widget.
/// For now, this provider generates static sample data, but it can later
/// fetch real-time user data from shared storage or Firebase.
struct DailySummaryProvider: TimelineProvider {
    
    /// Returns a placeholder entry used when the widget is loading or in preview mode.
    func placeholder(in context: Context) -> DailySummaryEntry {
        DailySummaryEntry(date: Date(), calories: 1250, goal: 1950, hydration: 6)
    }

    /// Returns a static snapshot entry for display in the widget gallery or previews.
    func getSnapshot(in context: Context, completion: @escaping (DailySummaryEntry) -> Void) {
        completion(placeholder(in: context))
    }

    /// Builds the widget timeline.
    /// - The widget currently refreshes every 30 minutes.
    /// - Future implementations could pull data dynamically from the app.
    func getTimeline(in context: Context, completion: @escaping (Timeline<DailySummaryEntry>) -> Void) {
        let entry = DailySummaryEntry(date: Date(), calories: 1524, goal: 1953, hydration: 7)
        let nextRefresh = Date().addingTimeInterval(1800) // 30 min refresh
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

// MARK: - View
/// The main widget view showing calorie and hydration progress.
struct DailySummaryWidgetEntryView: View {
    var entry: DailySummaryProvider.Entry

    /// Calculates calorie progress percentage as a value between 0 and 1.
    private var progress: Double {
        min(max(Double(entry.calories) / Double(entry.goal), 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            // MARK: Title
            Text("MacroMate")
                .font(.headline)
                .foregroundColor(.blue)

            // MARK: Calorie Section
            HStack {
                VStack(alignment: .leading) {
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.calories) / \(entry.goal)")
                        .bold()
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.blue, lineWidth: 6)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.6), value: progress)
                }
                .frame(width: 40, height: 40)
            }

            // MARK: Hydration Section
            ProgressView(value: Double(entry.hydration), total: 10)
                .tint(.cyan)
            Text("Hydration: \(entry.hydration)/10 cups")
                .font(.caption2)
                .foregroundColor(.secondary)

            // Optional: Debug timestamp (for testing refresh)
            // Text("Updated: \(entry.date.formatted(date: .omitted, time: .shortened))")
            //     .font(.caption2)
            //     .foregroundColor(.gray)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}
