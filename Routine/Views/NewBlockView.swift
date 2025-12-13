//
//  NewBlockView.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 12-12-25.
//

import SwiftUI
import SwiftData

struct NewBlockView: View
{
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title: String = ""
    @State private var startTime: Date = Calendar.current.date(bySettingHour: 6, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var endTime: Date = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var selectedWeekdays: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]
    @State private var isActive: Bool = true
    
    var body: some View
    {
        NavigationStack
        {
            Form
            {
                detailsSection
                timeSection
                daysSection
                activeSection
            }
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("New block")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar
            {
                ToolbarItem(placement: .cancellationAction)
                {
                    Button("Cancel")
                    {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction)
                {
                    Button("Save")
                    {
                        saveBlock()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
}

private extension NewBlockView
{
    var detailsSection: some View
    {
        Section("Details")
        {
            TextField("Block title", text: $title)
                .textInputAutocapitalization(.words)
        }
    }
    
    var timeSection: some View
    {
        Section("Time")
        {
            DatePicker(
                "Start",
                selection: $startTime,
                displayedComponents: .hourAndMinute
            )
            
            DatePicker(
                "End",
                selection: $endTime,
                displayedComponents: .hourAndMinute
            )
        }
    }
    
    var daysSection: some View
    {
        Section("Days")
        {
            VStack(alignment: .leading, spacing: 8)
            {
                Text("Repeat on")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 40), spacing: 8)], spacing: 8)
                {
                    ForEach(Weekday.allCases)
                    { day in
                        dayChip(for: day)
                    }
                }
                .padding(.top, 4)
            }
            .padding(.vertical, 4)
        }
    }
    
    var activeSection: some View
    {
        Section
        {
            Toggle("Active", isOn: $isActive)
        }
    }
    
    func dayChip(for weekday: Weekday) -> some View
    {
        let isSelected = selectedWeekdays.contains(weekday)
        
        return Button
        {
            if isSelected
            {
                selectedWeekdays.remove(weekday)
            }
            else
            {
                selectedWeekdays.insert(weekday)
            }
        }
        label:
        {
            Text(weekday.shortName)
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(width: 40, height: 32)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    Capsule()
                        .fill(
                            isSelected
                            ? Color.orange  // cámbialo a .orangeBrand cuando lo hagas global
                            : Color(.systemGray5)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    var isFormValid: Bool
    {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        endTime > startTime &&
        !selectedWeekdays.isEmpty
    }

    func saveBlock()
    {
        for weekday in selectedWeekdays
        {
            let block = RoutineBlock(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                weekday: weekday,
                startTime: startTime,
                endTime: endTime,
                isActive: isActive
            )
            
            modelContext.insert(block)
        }
        
        try? modelContext.save()
        dismiss()
    }
}

private extension Weekday
{
    var shortName: String
    {
        switch self
        {
        case .monday:    return "M"
        case .tuesday:   return "T"
        case .wednesday: return "W"
        case .thursday:  return "T"
        case .friday:    return "F"
        case .saturday:  return "S"
        case .sunday:    return "S"
        }
    }
}

#Preview
{
    NewBlockView()
}
