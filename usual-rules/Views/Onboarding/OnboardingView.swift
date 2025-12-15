//
//  OnboardingView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("didCompleteOnboarding") private var didCompleteOnboarding = false
    @State private var currentPage = 0
    
    var body: some View {
        TabView(selection: $currentPage) {
            // Page 1: What the app does
            OnboardingPage(
                title: "Welcome to Golf Skins",
                description: "Track your golf skins games and par 3 challenges with ease. Calculate winnings, manage standings, and settle up after each round.",
                systemImage: "figure.golf",
                pageNumber: 0,
                currentPage: $currentPage
            )
            
            // Page 2: How to start a game
            OnboardingPage(
                title: "Start a Game",
                description: "Select a game type, add players, choose a course, and start scoring. The app handles all calculations automatically.",
                systemImage: "play.circle.fill",
                pageNumber: 1,
                currentPage: $currentPage
            )
            
            // Page 3: Key rules
            OnboardingPage(
                title: "Key Rules",
                description: "• Skins rollover if tied\n• Hole 18 skins forfeited if tied\n• Par 3s: Must hit green and score par or better\n• Closest to pin wins on ties",
                systemImage: "book.fill",
                pageNumber: 2,
                currentPage: $currentPage,
                isLastPage: true,
                onComplete: {
                    didCompleteOnboarding = true
                }
            )
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

struct OnboardingPage: View {
    let title: String
    let description: String
    let systemImage: String
    let pageNumber: Int
    @Binding var currentPage: Int
    var isLastPage: Bool = false
    var onComplete: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: systemImage)
                .font(.system(size: 80))
                .foregroundColor(.blue)
                .padding(.bottom, 20)
            
            Text(title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            
            if isLastPage {
                Button {
                    onComplete?()
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            } else {
                Button {
                    withAnimation {
                        currentPage += 1
                    }
                } label: {
                    Text("Next")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
    }
}

