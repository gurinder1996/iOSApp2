//
//  SplashView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  A simple splash screen to show when the app first loads.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.brown.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Scavenger Hunt")
                    .font(.system(size: 40, weight: .heavy, design: .serif))
                    .foregroundColor(.white)
                
                Image(systemName: "magnifyingglass.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                ProgressView()
                    .controlSize(.large)
                    .tint(.white)
            }
        }
    }
}
