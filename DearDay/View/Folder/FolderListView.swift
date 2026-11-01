//
//  FolderListView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 메인 화면의 폴더 탭: 폴더 목록과 각 폴더의 디데이 수
struct FolderListView: View {
    @ObservedObject var viewModel: DDayViewModel
    /// 새 폴더 시트를 여는 동작 (메인 화면 툴바와 공유)
    var onAddFolder: () -> Void

    @State private var renamingFolder: DDayFolderItem?
    @State private var deletingFolder: DDayFolderItem?

    var body: some View {
        Group {
            if viewModel.folders.isEmpty {
                emptyView
            } else {
                List {
                    ForEach(viewModel.folders) { folder in
                        NavigationLink {
                            FolderDetailView(folderID: folder.id, viewModel: viewModel)
                        } label: {
                            FolderRow(name: folder.name, count: viewModel.dDayCount(inFolder: folder.id))
                        }
                        .listRowBackground(Color.ds(.surface))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                deletingFolder = folder
                            } label: {
                                Label("삭제", systemImage: "trash")
                            }
                            .tint(Color.ds(.destructive))

                            Button {
                                renamingFolder = folder
                            } label: {
                                Label("이름 변경", systemImage: "pencil")
                            }
                            .tint(Color.ds(.textSecondary))
                        }
                        .contextMenu {
                            Button {
                                renamingFolder = folder
                            } label: {
                                Label("이름 변경", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                deletingFolder = folder
                            } label: {
                                Label("폴더 삭제", systemImage: "trash")
                            }
                        }
                    }

                    Button(action: onAddFolder) {
                        Label("새 폴더", systemImage: "folder.badge.plus")
                            .dsFont(.callout)
                            .dsForeground(.textSecondary)
                    }
                    .listRowBackground(Color.ds(.surface))
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
        .dsBackground(.groupedBackground)
        .sheet(item: $renamingFolder) { folder in
            FolderEditorView(mode: .rename(currentName: folder.name)) { name in
                viewModel.renameFolder(folder.id, to: name)
            }
        }
        .alert(
            "폴더를 삭제하시겠습니까?",
            isPresented: Binding(get: { deletingFolder != nil }, set: { if !$0 { deletingFolder = nil } }),
            presenting: deletingFolder
        ) { folder in
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) { viewModel.deleteFolder(folder.id) }
        } message: { _ in
            Text("폴더 안의 디데이는 삭제되지 않고 디데이 탭에 그대로 남습니다.")
        }
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Image(systemName: "folder")
                .dsFont(.largeTitle)
                .dsForeground(.textTertiary)
            Text("폴더로 디데이를 정리해 보세요.")
                .dsFont(.title3)
                .dsForeground(.textSecondary)
            Text("상단의 + 버튼을 눌러 폴더를 추가할 수 있습니다.")
                .dsFont(.caption)
                .dsForeground(.textTertiary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// 폴더 한 줄: 아이콘, 이름, 디데이 수
struct FolderRow: View {
    let name: String
    let count: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "folder.fill")
                .dsFont(.title3)
                .dsForeground(.textTertiary)
            Text(name)
                .dsFont(.callout)
                .dsForeground(.textSecondary)
                .lineLimit(1)
            Spacer()
            Text("\(count)")
                .dsFont(.callout)
                .dsForeground(.textTertiary)
        }
        .padding(.vertical, 8)
    }
}
