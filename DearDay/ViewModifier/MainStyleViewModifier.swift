//
//  MainStyleViewModifier.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/28/24.
//

import SwiftUI

private struct MainTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textSecondary)
            .dsFont(.title3)
            .lineLimit(1)
    }
}

private struct MainDDayText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textSecondary)
            .dsFont(.largeTitle)
    }
}

private struct MainErrorText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.destructive)
            .dsFont(.callout)
    }
}

private struct MainDate: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textTertiary)
            .dsFont(.callout)
    }
}

private struct MainRepeatType: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textTertiary)
            .dsFont(.caption)
    }
}

extension View {
    func asMainTitle() -> some View {
        modifier(MainTitle())
    }
    
    func asMainDDayText() -> some View {
        modifier(MainDDayText())
    }
    
    func asMainErrorText() -> some View {
        modifier(MainErrorText())
    }
    
    func asMainDate() -> some View {
        modifier(MainDate())
    }
    
    func asMainRepeatType() -> some View {
        modifier(MainRepeatType())
    }
}
