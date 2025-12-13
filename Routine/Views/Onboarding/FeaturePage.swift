//
//  FeaturePage.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 13-12-25.
//

import SwiftUI

struct FeaturePage: View
{
    var onFinish: (() -> Void)? = nil
    
    var body: some View
    {
        VStack
        {
            Text("Features")
                .font(.title)
                .fontWeight(.semibold)
                .padding(.bottom)
                .padding(.top, 100)
            
            FeatureCard(iconName: "calendar.badge.clock",
                        description: "Design smart focus blocks instead of relying on motivation.")
            
            FeatureCard(iconName: "clock.arrow.trianglehead.counterclockwise.rotate.90",
                        description: "Let your focus blocks bring structure to every day.")
            
            FeatureCard(iconName: "trophy.fill",
                        description: "See your day as a line of wins, block after block.")

            Spacer()

            Button
            {
                finishOnboarding()
            }
            label:
            {
                Text("Get Started")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.white.opacity(0.2), in: .capsule)
                    .overlay(
                        Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding()
    }
    
    private func finishOnboarding()
    {
        withAnimation(.easeInOut(duration: 0.25))
        {
            if let onFinish
            {
                onFinish()
            }
        }
    }
}

#Preview
{
    FeaturePage()
        .frame(maxHeight: .infinity)
        .background(Gradient(colors: gradientColors))
        .foregroundStyle(.white)
}



