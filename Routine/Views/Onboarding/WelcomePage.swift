//
//  WelcomePage.swift
//  Routine
//
//  Created by Adolfo Gerard Montilla Gonzalez on 13-12-25.
//

import SwiftUI

struct WelcomePage: View
{
    var body: some View
    {
        VStack
        {
            ZStack
            {
                RoundedRectangle(cornerRadius: 30)
                    .frame(width: 150, height: 150)
                    .foregroundStyle(.tint)

                Image(systemName: "clock.arrow.trianglehead.2.counterclockwise.rotate.90")
                    .font(.system(size: 70))
                    .foregroundStyle(.white)
            }
            
            Text("Welcome to Routine")
                .font(.title)
                .fontWeight(.semibold)
                .padding(.top)
            
            Text("Design your day in focus blocks, and stay in control of your time.")
                .font(.title2)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview
{
    WelcomePage()
}
