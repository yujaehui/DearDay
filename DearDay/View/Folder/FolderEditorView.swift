//
//  FolderEditorView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 폴더 추가 / 이름 변경 시트
struct FolderEditorView: View {
    enum Mode {
        case add
        case rename(currentName: String)
    }

    let mode: Mode
    /// 저장한 이름을 넘긴다. 공백만 있는 이름은 저장할 수 없다.
    var onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @FocusState private var isFocused: Bool

    private let maxLength = 20

    init(mode: Mode, onSave: @escaping (String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        if case .rename(let currentName) = mode {
            _name = State(initialValue: currentName)
        } else {
            _name = State(initialValue: "")
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var title: String {
        if case .rename = mode { return "폴더 이름 변경" }
        return "새 폴더"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Image(systemName: "folder")
                    .dsFont(.largeTitle)
                    .dsForeground(.textSecondary)
                    .padding(.top, 32)

                TextField("폴더 이름", text: $name)
                    .dsFont(.title3)
                    .dsForeground(.textPrimary)
                    .multilineTextAlignment(.center)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .onSubmit(save)
                    .onChange(of: name) { newValue in
                        if newValue.count > maxLength {
                            name = String(newValue.prefix(maxLength))
                        }
                    }
                    .padding(.vertical, 14)
                    .padding(.horizontal, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.ds(.surface))
                    )
                    .padding(.horizontal, 24)
                    .padding(.top, 12)

                Text("\(trimmedName.count)/\(maxLength)")
                    .dsFont(.caption)
                    .dsForeground(.textTertiary)

                Spacer()
            }
            .frame(maxWidth: .infinity)
            .dsBackground(.groupedBackground)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("취소") { dismiss() }
                        .dsForeground(.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("저장", action: save)
                        .dsFont(.headline)
                        .dsForeground(trimmedName.isEmpty ? .textTertiary : .textPrimary)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear { isFocused = true }
        }
        .presentationDetents([.medium])
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        onSave(trimmedName)
        dismiss()
    }
}
