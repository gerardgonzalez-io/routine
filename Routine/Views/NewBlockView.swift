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
    
    @Query(sort: \RoutineBlock.startTime)
    private var allBlocks: [RoutineBlock]
    
    private let blockToEdit: RoutineBlock?
    
    @State private var title: String
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var selectedWeekdays: Set<Weekday>
    @State private var isActive: Bool
    @State private var showConflictAlert = false
    @State private var conflictMessage = ""
    @FocusState private var isTitleFocused: Bool

    init(blockToEdit: RoutineBlock? = nil)
    {
        self.blockToEdit = blockToEdit
        
        let calendar = Calendar.current
        let now = Date()
        let defaultStart = calendar.date(bySettingHour: 6, minute: 0, second: 0, of: now) ?? now
        let defaultEnd = calendar.date(bySettingHour: 8, minute: 0, second: 0, of: now) ?? now
        
        if let block = blockToEdit
        {
            _title = State(initialValue: block.title)
            _startTime = State(initialValue: block.startTime)
            _endTime = State(initialValue: block.endTime)
            _selectedWeekdays = State(initialValue: [block.weekday])
            _isActive = State(initialValue: block.isActive)
        }
        else
        {
            _title = State(initialValue: "")
            _startTime = State(initialValue: defaultStart)
            _endTime = State(initialValue: defaultEnd)
            _selectedWeekdays = State(initialValue: [.monday, .tuesday, .wednesday, .thursday, .friday])
            _isActive = State(initialValue: true)
        }
    }
    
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
                if isEditing {
                    deleteSection
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
            .navigationTitle(blockToEdit == nil ? "New block" : "Edit block")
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
            .alert("Time conflict", isPresented: $showConflictAlert)
            {
                Button("OK", role: .cancel) { }
            } message: {
                Text(conflictMessage)
            }
        }
    }
}

private extension NewBlockView
{
    var isEditing: Bool { blockToEdit != nil }
    
    var detailsSection: some View
    {
        Section("Details")
        {
            HStack {
                TextField("Block title", text: $title)
                    .textInputAutocapitalization(.words)
                    .focused($isTitleFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        isTitleFocused = false
                    }

                if !title.isEmpty
                {
                    Button
                    {
                        title = ""
                    }
                    label:
                    {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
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
            if isEditing
            {
                if let day = selectedWeekdays.first
                {
                    HStack
                    {
                        Text("Day")
                        Spacer()
                        Text(day.displayName)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            else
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
                            ? Color.orange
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
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let editingBlock = blockToEdit
        {
            guard let weekday = selectedWeekdays.first else { return }
            
            if hasConflict(weekday: weekday, start: startTime, end: endTime, ignoring: editingBlock)
            {
                conflictMessage = "This time range overlaps with another block on \(weekday.displayName)."
                showConflictAlert = true
                return
            }
            
            editingBlock.title = trimmedTitle
            editingBlock.weekday = weekday
            editingBlock.startTime = startTime
            editingBlock.endTime = endTime
            editingBlock.isActive = isActive
            
            try? modelContext.save()

            if editingBlock.isActive
            {
                NotificationManager.shared.scheduleNotification(for: editingBlock)
            }
            else
            {
                NotificationManager.shared.cancelNotification(for: editingBlock)
            }
            
            dismiss()
        }
        else
        {
            for weekday in selectedWeekdays
            {
                if hasConflict(weekday: weekday, start: startTime, end: endTime)
                {
                    conflictMessage = "This time range overlaps with another block on \(weekday.displayName)."
                    showConflictAlert = true
                    return
                }
            }
            
            for weekday in selectedWeekdays
            {
                let block = RoutineBlock(
                    title: trimmedTitle,
                    weekday: weekday,
                    startTime: startTime,
                    endTime: endTime,
                    isActive: isActive
                )
                
                modelContext.insert(block)

                NotificationManager.shared.scheduleNotification(for: block)
            }
            
            try? modelContext.save()
            dismiss()
        }
    }
    
    func hasConflict(
        weekday: Weekday,
        start: Date,
        end: Date,
        ignoring blockToIgnore: RoutineBlock? = nil
    ) -> Bool
    {
        let blocksSameDay = allBlocks.filter {
            $0.weekday == weekday && $0.id != blockToIgnore?.id
        }
        
        for block in blocksSameDay
        {
            let existingStart = block.startTime
            let existingEnd = block.endTime
            
            if start < existingEnd && end > existingStart
            {
                return true
            }
        }
        
        return false
    }
    
    var deleteSection: some View
    {
        Section
        {
            Button(role: .destructive)
            {
                deleteBlock()
            }
            label:
            {
                HStack
                {
                    Spacer()
                    Text("Delete block")
                    Spacer()
                }
            }
        }
    }

    func deleteBlock()
    {
        guard let editingBlock = blockToEdit else { return }
        
        NotificationManager.shared.cancelNotification(for: editingBlock)
        
        modelContext.delete(editingBlock)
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
