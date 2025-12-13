//
//  ScheduleView.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 12-12-25.
//

import SwiftUI
import SwiftData

struct ScheduleView: View
{
    @Environment(\.modelContext) private var modelContext
    
    // Todos los bloques de la semana, ordenados por día y hora
    @Query(
        sort: [
            SortDescriptor(\RoutineBlock.weekdayRawValue),
            SortDescriptor(\RoutineBlock.startTime)
        ]
    )
    private var allBlocks: [RoutineBlock]
    
    @State private var editingBlock: RoutineBlock?
    
    var body: some View
    {
        List
        {
            ForEach(Weekday.allCases)
            { day in
                let dayBlocks = blocks(for: day)
                
                if !dayBlocks.isEmpty
                {
                    Section(day.displayName)
                    {
                        ForEach(dayBlocks)
                        { block in
                            Button
                            {
                                editingBlock = block
                            }
                            label:
                            {
                                row(for: block)
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete
                        { indexSet in
                            delete(at: indexSet, in: dayBlocks)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editingBlock)
        { block in
            NewBlockView(blockToEdit: block)
        }
    }
}

// MARK: - Helpers

private extension ScheduleView
{
    func blocks(for weekday: Weekday) -> [RoutineBlock]
    {
        allBlocks.filter { $0.weekday == weekday }
    }
    
    func row(for block: RoutineBlock) -> some View
    {
        HStack(spacing: 12)
        {
            // Iconito con gradiente, estilo tarjeta de ejemplo
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.orangeBrand, Color.orangeSoft],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Image(systemName: "timer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 40, height: 40)
            
            // Título + horario
            VStack(alignment: .leading, spacing: 4) {
                Text(block.title)
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Text(timeRangeString(for: block))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Estado + chevron
            HStack(spacing: 8) {
                Circle()
                    .fill(block.isActive ? Color.orangeBrand : Color.gray.opacity(0.5))
                    .frame(width: 8, height: 8)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
    
    
    func timeRangeString(for block: RoutineBlock) -> String
    {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: block.startTime)) – \(formatter.string(from: block.endTime))"
    }
    
    func delete(at offsets: IndexSet, in dayBlocks: [RoutineBlock])
    {
        for index in offsets
        {
            let block = dayBlocks[index]
            modelContext.delete(block)
        }
        
        try? modelContext.save()
    }
}

// MARK: - Preview

#Preview
{
    NavigationStack {
        ScheduleView()
    }
}
