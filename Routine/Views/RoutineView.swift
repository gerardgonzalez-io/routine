//
//  RoutineView.swift
//  Routine
//
//  Created by Adolfo on 11-12-25.
//

import SwiftUI

struct RoutineView: View
{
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
                ToolbarItem(placement: .topBarTrailing)
                {
                    Button
                    {

                    }
                    label:
                    {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .padding(8)
                    }
                }
            }
        }
    }
}

private extension RoutineView
{
    
    var headerSection: some View
    {
        VStack(alignment: .leading, spacing: 10)
        {
            Text("Wednesday")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            Text("December 11, 2025")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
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
    
    var cardsSection: some View
    {
        VStack(alignment: .leading, spacing: 18)
        {
            RoutineBlockCardView(
                title: "Gym",
                timeRange: "6:00 – 8:00",
                motivationText: "One block at a time builds your future.",
                isActive: true
            )
            
            RoutineBlockCardView(
                title: "C Study",
                timeRange: "10:30 – 12:30",
                motivationText: "One block at a time builds your future.",
                isActive: true
            )
            
            RoutineBlockCardView(
                title: "iOS Study",
                timeRange: "15:00 – 19:00",
                motivationText: "One block at a time builds your future.",
                isActive: true
            )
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
                
                HStack(alignment: .center, spacing: 8) {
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

private extension Color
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
