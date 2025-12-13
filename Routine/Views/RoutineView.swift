//
//  RoutineView.swift
//  Routine
//
//  Created by Adolfo on 11-12-25.
//

import SwiftUI
import SwiftData

private enum BlockSheetMode: Identifiable
{
    case new
    case edit(RoutineBlock)
    
    var id: String
    {
        switch self
        {
        case .new: return "new"
        case .edit(let block): return block.id.uuidString
        }
    }
}

struct RoutineView: View
{
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \RoutineBlock.startTime)
    private var allBlocks: [RoutineBlock]
    
    @State private var sheetMode: BlockSheetMode?
    
    var body: some View
    {
        NavigationStack
        {
            ZStack
            {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView
                {
                    VStack(alignment: .leading, spacing: 24)
                    {
                        headerSection
                        cardsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar
            {
                ToolbarItem(placement: .topBarLeading)
                {
                    NavigationLink {
                        ScheduleView()
                    } label: {
                        Image(systemName: "calendar")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(8)
                    }
                }

                ToolbarItem(placement: .topBarTrailing)
                {
                    Button
                    {
                        sheetMode = .new
                    }
                    label:
                    {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(8)
                    }
                }
            }
            .sheet(item: $sheetMode)
            { mode in
                switch mode
                {
                case .new:
                    NewBlockView()
                case .edit(let block):
                    NewBlockView(blockToEdit: block)
                }
            }
        }
    }
}

private extension RoutineView
{
    var todayWeekday: Weekday
    {
        let calendar = Calendar.current
        let systemWeekday = calendar.component(.weekday, from: Date())
        
        switch systemWeekday
        {
        case 1: return .sunday
        case 2: return .monday
        case 3: return .tuesday
        case 4: return .wednesday
        case 5: return .thursday
        case 6: return .friday
        case 7: return .saturday
        default: return .monday
        }
    }

    var todaysBlocks: [RoutineBlock]
    {
        allBlocks
            .filter { $0.weekday == todayWeekday }
            .sorted { $0.startTime < $1.startTime }
    }

    var dayNameString: String
    {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: Date())
    }
    
    var fullDateString: String
    {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: Date())
    }
    
    func timeRangeString(for block: RoutineBlock) -> String
    {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: block.startTime)) – \(formatter.string(from: block.endTime))"
    }

    var headerSection: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            Text(dayNameString)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            Text(fullDateString)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if !todaysBlocks.isEmpty
            {
                HStack(spacing: 8)
                {
                    Image(systemName: "target")
                        .font(.system(size: 13, weight: .semibold))
                    
                    Text("Your focus blocks for today")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundStyle(Color.orangeBrand)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(Color.orangeBrand.opacity(0.12))
                )
                .padding(.top, 2)
            }
        }
    }
    
    var cardsSection: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            if todaysBlocks.isEmpty
            {
                VStack(alignment: .leading, spacing: 8)
                {
                    Text("No blocks for today")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Text("Tap + to create your first focus block.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)
            }
            else
            {
                ForEach(todaysBlocks)
                { block in
                    Button
                    {
                        sheetMode = .edit(block)
                    }
                    label:
                    {
                        RoutineBlockCardView(
                            title: block.title,
                            timeRange: timeRangeString(for: block),
                            motivationText: "One block at a time builds your future.",
                            isActive: block.isActive
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct RoutineBlockCardView: View
{
    let title: String
    let timeRange: String
    let motivationText: String
    let isActive: Bool
    
    var body: some View
    {
        ZStack
        {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.orangeBrand)
                .overlay(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.22),
                            .white.opacity(0.03)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(.white.opacity(0.18), lineWidth: 0.8)
                )
            
            VStack(alignment: .leading, spacing: 18)
            {
                HStack(spacing: 10)
                {
                    ZStack
                    {
                        Circle()
                            .fill(.white.opacity(0.22))
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: "timer")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    
                    Text(title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text(isActive ? "Active" : "Inactive")
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(.white.opacity(isActive ? 0.30 : 0.16))
                        )
                        .foregroundStyle(.white)
                }
                
                Text(timeRange)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                
                HStack(alignment: .center, spacing: 8)
                {
                    Text(motivationText)
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.92))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    Circle()
                        .fill(isActive ? .white.opacity(0.9) : .white.opacity(0.4))
                        .frame(width: 10, height: 10)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .frame(maxWidth: .infinity)
    }
}

extension Color
{
    /// #F97316
    static let orangeBrand = Color(
        red: 249/255,
        green: 115/255,
        blue: 22/255
    )
    
    /// #FDBA74
    static let orangeSoft = Color(
        red: 253/255,
        green: 186/255,
        blue: 116/255
    )
}

#Preview
{
    RoutineView()
}
