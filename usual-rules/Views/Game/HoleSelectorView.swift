//
//  HoleSelectorView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct HoleSelectorView: View {
    let game: Game
    @Binding var selectedHole: Int
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...18, id: \.self) { holeNumber in
                        HoleButton(
                            holeNumber: holeNumber,
                            status: holeStatus(for: holeNumber),
                            isSelected: selectedHole == holeNumber
                        ) {
                            withAnimation {
                                selectedHole = holeNumber
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 50)
            .background(Color(uiColor: .secondarySystemBackground))
            .onAppear {
                proxy.scrollTo(selectedHole, anchor: .center)
            }
            .onChange(of: selectedHole) { _, newValue in
                withAnimation {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }
    
    private func holeStatus(for holeNumber: Int) -> HoleStatus {
        if holeNumber == game.currentHole {
            return .current
        } else if holeNumber < game.currentHole && GameProgressService.isHoleComplete(game: game, holeNumber: holeNumber) {
            return .completed
        } else {
            return .future
        }
    }
}

enum HoleStatus {
    case completed
    case current
    case future
}

struct HoleButton: View {
    let holeNumber: Int
    let status: HoleStatus
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("\(holeNumber)")
                .font(.subheadline.weight(isSelected ? .bold : .regular))
                .frame(width: 36, height: 36)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(Circle())
                .overlay {
                    if status == .current {
                        Circle()
                            .stroke(Color.accentColor, lineWidth: 2)
                    }
                }
        }
    }
    
    private var backgroundColor: Color {
        if isSelected {
            return .accentColor
        }
        switch status {
        case .completed:
            return Color(uiColor: .systemGray4)
        case .current:
            return Color(uiColor: .systemGray5)
        case .future:
            return Color(uiColor: .systemGray6)
        }
    }
    
    private var foregroundColor: Color {
        isSelected ? .white : .primary
    }
}

