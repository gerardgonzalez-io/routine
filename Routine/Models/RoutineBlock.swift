//
//  RoutineBlock.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 11-12-25.
//

import Foundation
import SwiftData

@Model
final class RoutineBlock
{
    @Attribute(.unique) var id: UUID
    var title: String
    var weekdayRawValue: Int
    var startTime: Date
    var endTime: Date
    var isActive: Bool

    var weekday: Weekday
    {
        get { Weekday(rawValue: weekdayRawValue) ?? .monday }
        set { weekdayRawValue = newValue.rawValue }
    }

    init(
        title: String,
        weekday: Weekday,
        startTime: Date,
        endTime: Date,
        isActive: Bool = true
    ) {
        self.id = UUID()
        self.title = title
        self.weekdayRawValue = weekday.rawValue
        self.startTime = startTime
        self.endTime = endTime
        self.isActive = isActive
    }
}
