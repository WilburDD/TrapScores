//
//  TrapScores_Widgets.swift
//  TrapScores Widgets
//
//  Created by Doxie Davis on 10/26/23.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    
    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        if context.isPreview {
            let date = Date()
            completion(SimpleEntry(date: date))
        } else {
            let date = Date()
            completion(SimpleEntry(date: date))
        }
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
    }
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date())
    }
    
    func snapshot(in context: Context) async -> SimpleEntry {
        if context.isPreview {
            SimpleEntry(date: Date())
        } else {
            SimpleEntry(date: Date())
        }
    }
}

//    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
//        var entries: [SimpleEntry] = []
//
//        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
//        let currentDate = Date()
//        for hourOffset in 0 ..< 5 {
//            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
//            let entry = SimpleEntry(date: entryDate, configuration: configuration)
//            entries.append(entry)
//        }
//
//        return Timeline(entries: entries, policy: .atEnd)
//    }
//
//    func recommendations() -> [AppIntentRecommendation<ConfigurationAppIntent>] {
//        // Create an array with all the preconfigured widgets to show.
//        [AppIntentRecommendation(intent: ConfigurationAppIntent(), description: "Example Widget")]
//    }


struct SimpleEntry: TimelineEntry {
    let date: Date
    //    let configuration: ConfigurationAppIntent
}

struct TrapScores_WidgetsEntryView : View {
    
    @Environment(\.widgetFamily) var widgetFamily
    var entry: Provider.Entry
    
    var body: some View {
        
        switch widgetFamily {
        case .accessoryCorner:
            ComplicationCorner()
        case .accessoryCircular:
            ComplicationCircular()
        case .accessoryRectangular:
            Text("TrapScores")
        case .accessoryInline:
            Text("TrapScores")
        @unknown default:
            //mandatory as there are more widget families as in lockscreen widgets etc
            Text("AppIcon")
        }
    }
}

@main
struct TrapScores_Widgets: Widget {
    let kind: String = "TrapScores_Complications"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            TrapScores_WidgetsEntryView(entry: entry)
                .containerBackground(.fill.secondary, for: .widget)
        }
        .configurationDisplayName("TrapScores")
        .description("This will launch TrapScores App")
        .supportedFamilies([.accessoryCorner, .accessoryCircular])
    }
}

struct ComplicationCircular: View {
    var body: some View {
        Image("Graphic Circular")
            .widgetAccentable(true)
            .unredacted()
    }
}
struct ComplicationCorner: View {
    var body: some View {
        Image("Graphic Circular")
            .widgetAccentable(true)
            .unredacted()
    }
}

#Preview(as: .accessoryCircular) {
    TrapScores_Widgets()
} timeline: {
    SimpleEntry(date: .now)
}

