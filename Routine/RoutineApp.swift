//
//  RoutineApp.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 11-12-25.
//

import SwiftUI
import SwiftData

@main
struct RoutineApp: App
{

    var sharedModelContainer: ModelContainer =
    {
        let schema = Schema([
            RoutineBlock.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do
        {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        }
        catch
        {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene
    {
        WindowGroup
        {
            RoutineView()
                .task
                {
                    await NotificationManager.shared.requestAuthorizationIfNeeded()
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
