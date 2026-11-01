//
//  RowStyleViewModifier.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/28/24.
//

import SwiftUI

private struct RowTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textSecondary)
            .dsFont(.callout)
            .lineLimit(1)
    }
}

private struct RowDDayText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textSecondary)
            .dsFont(.title3)
    }
}

private struct RowDate: ViewModifier {
    func body(content: Content) -> some View {
        content
            .dsForeground(.textTertiary)
            .dsFont(.caption)
    }
}

extension View {
    func asRowTitle() -> some View {
        modifier(RowTitle())
    }
    
    func asRowDDayText() -> some View {
        modifier(RowDDayText())
    }
    
    func asRowDate() -> some View {
        modifier(RowDate())
    }
}
