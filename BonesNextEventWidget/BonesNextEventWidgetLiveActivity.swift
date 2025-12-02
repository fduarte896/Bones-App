//
//  BonesNextEventWidgetLiveActivity.swift
//  BonesNextEventWidget
//
//  Created by Felipe Duarte on 10/10/25.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct BonesNextEventWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct BonesNextEventWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BonesNextEventWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension BonesNextEventWidgetAttributes {
    fileprivate static var preview: BonesNextEventWidgetAttributes {
        BonesNextEventWidgetAttributes(name: "World")
    }
}

extension BonesNextEventWidgetAttributes.ContentState {
    fileprivate static var smiley: BonesNextEventWidgetAttributes.ContentState {
        BonesNextEventWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: BonesNextEventWidgetAttributes.ContentState {
         BonesNextEventWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: BonesNextEventWidgetAttributes.preview) {
   BonesNextEventWidgetLiveActivity()
} contentStates: {
    BonesNextEventWidgetAttributes.ContentState.smiley
    BonesNextEventWidgetAttributes.ContentState.starEyes
}
