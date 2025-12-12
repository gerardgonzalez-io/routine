//
//  Weekday.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 11-12-25.
//

import Foundation

enum Weekday: Int, Codable, CaseIterable, Identifiable
{
    case monday = 1
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    var id: Int { rawValue }

    var displayName: String
    {
        switch self
        {
        case .monday:    return "Monday"
        case .tuesday:   return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday:  return "Thursday"
        case .friday:    return "Friday"
        case .saturday:  return "Saturday"
        case .sunday:    return "Sunday"
        }
    }
}
