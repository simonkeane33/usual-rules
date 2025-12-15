//
//  HandicapCalculatorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Testing
@testable import usual_rules

struct HandicapCalculatorTests {
    
    @Test func handicap10_strokeIndex10_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 10.0, strokeIndex: 10)
        #expect(strokes == 1)
    }
    
    @Test func handicap10_strokeIndex11_returns0() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 10.0, strokeIndex: 11)
        #expect(strokes == 0)
    }
    
    @Test func handicap18_strokeIndex18_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 18.0, strokeIndex: 18)
        #expect(strokes == 1)
    }
    
    @Test func handicap23_strokeIndex5_returns2() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 23.0, strokeIndex: 5)
        #expect(strokes == 2)
    }
    
    @Test func handicap23_strokeIndex6_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 23.0, strokeIndex: 6)
        #expect(strokes == 1)
    }
    
    @Test func handicap36_strokeIndex18_returns2() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 36.0, strokeIndex: 18)
        #expect(strokes == 2)
    }
    
    @Test func handicap40_strokeIndex4_returns3() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 40.0, strokeIndex: 4)
        #expect(strokes == 3)
    }
    
    @Test func handicap40_strokeIndex5_returns2() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 40.0, strokeIndex: 5)
        #expect(strokes == 2)
    }
    
    // Decimal handicap tests
    @Test func handicap101_roundsTo10_strokeIndex10_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 10.1, strokeIndex: 10)
        #expect(strokes == 1) // 10.1 rounds to 10
    }
    
    @Test func handicap148_roundsTo15_strokeIndex15_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 14.8, strokeIndex: 15)
        #expect(strokes == 1) // 14.8 rounds to 15
    }
    
    @Test func handicap148_roundsTo15_strokeIndex16_returns0() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 14.8, strokeIndex: 16)
        #expect(strokes == 0) // 14.8 rounds to 15, so SI 16 gets 0 strokes
    }
    
    @Test func handicap185_roundsTo19_strokeIndex1_returns2() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 18.5, strokeIndex: 1)
        #expect(strokes == 2) // 18.5 rounds to 19, so 1 stroke on all + 1 on SI 1
    }
    
    @Test func handicap183_roundsTo18_strokeIndex18_returns1() {
        let strokes = HandicapCalculator.strokesReceived(handicap: 18.3, strokeIndex: 18)
        #expect(strokes == 1) // 18.3 rounds to 18, so SI 18 gets 1 stroke
    }
}

