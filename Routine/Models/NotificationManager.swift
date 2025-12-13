//
//  NotificationManager.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 13-12-25.
//

import Foundation
import UserNotifications

protocol NotificationScheduling: AnyObject
{
    func requestAuthorizationIfNeeded() async
    func scheduleNotification(for block: RoutineBlock)
    func cancelNotification(for block: RoutineBlock)
}

final class NotificationManager: NotificationScheduling
{
    static let shared = NotificationManager()
    
    private let center: UNUserNotificationCenter
    private let calendar: Calendar
    
    init(
        center: UNUserNotificationCenter = .current(),
        calendar: Calendar = .current
    ) {
        self.center = center
        self.calendar = calendar
    }
    
    // MARK: - Authorization
    
    func requestAuthorizationIfNeeded() async
    {
        let settings = await center.notificationSettings()
        
        guard settings.authorizationStatus == .notDetermined else {
            return
        }
        
        do {
            _ = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            // Para MVP, ignoramos error. Podrías loguearlo si quieres.
            print("Notification authorization failed: \(error)")
        }
    }
    
    // MARK: - Scheduling
    
    func scheduleNotification(for block: RoutineBlock)
    {
        // Si el bloque está inactivo, no programamos nada.
        guard block.isActive else {
            cancelNotification(for: block)
            return
        }
        
        // Calculamos 15 minutos antes de la hora de inicio
        let fifteenMinutesBefore = calendar.date(byAdding: .minute, value: -15, to: block.startTime) ?? block.startTime
        
        // Componentes de hora y minuto
        let timeComponents = calendar.dateComponents([.hour, .minute], from: fifteenMinutesBefore)
        
        // Día de la semana en formato Calendar (1 = Sunday ... 7 = Saturday)
        var dateComponents = DateComponents()
        dateComponents.weekday = systemWeekday(from: block.weekday)
        dateComponents.hour = timeComponents.hour
        dateComponents.minute = timeComponents.minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let content = UNMutableNotificationContent()
        content.title = block.title
        content.body = makeBodyText(for: block)
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: block.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func cancelNotification(for block: RoutineBlock)
    {
        center.removePendingNotificationRequests(withIdentifiers: [block.id.uuidString])
    }
    
    // MARK: - Helpers
    
    private func systemWeekday(from weekday: Weekday) -> Int
    {
        // Calendar: 1 = Sunday, 2 = Monday, ...
        switch weekday {
        case .sunday:    return 1
        case .monday:    return 2
        case .tuesday:   return 3
        case .wednesday: return 4
        case .thursday:  return 5
        case .friday:    return 6
        case .saturday:  return 7
        }
    }
    
    private func makeBodyText(for block: RoutineBlock) -> String
    {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        
        let start = formatter.string(from: block.startTime)
        let end = formatter.string(from: block.endTime)
        
        return "From \(start) to \(end). One block at a time builds your future."
    }
}
