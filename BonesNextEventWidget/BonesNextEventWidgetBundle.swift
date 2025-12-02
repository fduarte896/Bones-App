//
//  BonesNextEventWidgetBundle.swift
//  BonesNextEventWidget
//
//  Created by Felipe Duarte on 10/10/25.
//

import WidgetKit
import SwiftUI

@main
struct BonesNextEventWidgetBundle: WidgetBundle {
    var body: some Widget {
        BonesNextEventWidget()
        BonesNextEventWidgetControl()
        BonesNextEventWidgetLiveActivity()
    }
}
