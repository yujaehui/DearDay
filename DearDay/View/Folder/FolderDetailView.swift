//
//  FolderDetailView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 폴더 안의 디데이 목록. 여기서 추가한 디데이는 이 폴더에 바로 저장된다.
struct FolderDetailView: View {
    let folderID: String
    @ObservedObject var viewModel: DDayViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var isPresentedSelectDDayTypeAlertView = false
    @State private var navigateToAddDDayView = false
    @State private var selectedDDayType: DDayType = .dDay
    @State private var isPresentedRename = false
    @State private var isPresentedDeleteAlert = false

    private var folder: DDayFolderItem? {
        viewModel.folders.first { $0.id == folderID }
    }

    private var items: [DDayItem] {
        viewModel.dDayItems(inFolder: folderID)
    }

    var body: some View {
        ZStack {
            if items.isEmpty {
                VStack(spacing: 10) {
                    Text("아직 이 폴더에 디데이가 없습니다.")
                        .dsFont(.title3)
                        .dsForeground(.textSecondary)
                    Text("상단의 + 버튼을 눌러 이 폴더에 디데이를 추가할 수 있습니다.")
                        .dsFont(.caption)
                        .dsForeground(.textTertiary)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .dsBackground(.groupedBackground)
            } else {
                List {
                    ForEach(items, id: \.pk) { dDayItem in
                        NavigationLink(destination: DDayDetailView(dDayItem: dDayItem, viewModel: viewModel)) {
                            DDayCardView(dDayItem: dDayItem, dDayText: viewModel.dDayText[dDayItem.pk] ?? "")
                        }
                        .listRowBackground(Color.ds(.surface))
                        .contextMenu { MoveToFolderMenu(dDayItem: dDayItem, viewModel: viewModel) }
                    }
                }
                .listStyle(.grouped)
                .scrollContentBackground(.hidden)
                .dsBackground(.groupedBackground)
            }

            if isPresentedSelectDDayTypeAlertView {
                SelectDDayTypeAlertView(
                    isPresentedSelectDDayTypeAlertView: $isPresentedSelectDDayTypeAlertView,
                    selectedDDayType: $selectedDDayType,
                    navigateToAddDDayView: $navigateToAddDDayView
                )
            }
        }
        .navigationTitle(folder?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $navigateToAddDDayView) {
            AddDDayView(type: selectedDDayType, folderID: folderID)
                .environmentObject(viewModel)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isPresentedSelectDDayTypeAlertView.toggle()
                } label: {
                    Image(systemName: "plus")
                        .dsForeground(.textSecondary)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        isPresentedRename = true
                    } label: {
                        Label("폴더 이름 변경", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        isPresentedDeleteAlert = true
                    } label: {
                        Label("폴더 삭제", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .dsForeground(.textSecondary)
                        .rotationEffect(.degrees(90))
                }
            }
        }
        .sheet(isPresented: $isPresentedRename) {
            FolderEditorView(mode: .rename(currentName: folder?.name ?? "")) { name in
                viewModel.renameFolder(folderID, to: name)
            }
        }
        .alert("폴더를 삭제하시겠습니까?", isPresented: $isPresentedDeleteAlert) {
            Button("취소", role: .cancel) { }
            Button("삭제", role: .destructive) {
                viewModel.deleteFolder(folderID)
                dismiss()
            }
        } message: {
            Text("폴더 안의 디데이는 삭제되지 않고 디데이 탭에 그대로 남습니다.")
        }
    }
}

/// 디데이를 다른 폴더로 옮기는 메뉴 (목록에서 길게 눌렀을 때)
struct MoveToFolderMenu: View {
    let dDayItem: DDayItem
    @ObservedObject var viewModel: DDayViewModel

    var body: some View {
        Menu {
            Button {
                viewModel.moveDDay(dDayItem, toFolder: nil)
            } label: {
                if dDayItem.folderID == nil {
                    Label("폴더 없음", systemImage: "checkmark")
                } else {
                    Text("폴더 없음")
                }
            }
            ForEach(viewModel.folders) { folder in
                Button {
                    viewModel.moveDDay(dDayItem, toFolder: folder.id)
                } label: {
                    if dDayItem.folderID == folder.id {
                        Label(folder.name, systemImage: "checkmark")
                    } else {
                        Text(folder.name)
                    }
                }
            }
        } label: {
            Label("폴더 이동", systemImage: "folder")
        }
    }
}

/// 디데이 추가/수정 화면의 폴더 선택 줄. 메뉴에서 바로 새 폴더도 만들 수 있다.
struct FolderPickerRow: View {
    @Binding var folderID: String?
    @ObservedObject var viewModel: DDayViewModel

    @State private var isPresentedAddFolder = false

    private var selectedName: String {
        guard let folderID, let folder = viewModel.folders.first(where: { $0.id == folderID }) else {
            return "없음"
        }
        return folder.name
    }

    var body: some View {
        HStack {
            Text("폴더")
                .dsForeground(.textPrimary)
            Spacer()
            Menu {
                Button("없음") { folderID = nil }
                ForEach(viewModel.folders) { folder in
                    Button(folder.name) { folderID = folder.id }
                }
                Divider()
                Button {
                    isPresentedAddFolder = true
                } label: {
                    Label("새 폴더 만들기", systemImage: "folder.badge.plus")
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedName)
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .dsFont(.caption)
                }
                .dsForeground(.textSecondary)
            }
        }
        .sheet(isPresented: $isPresentedAddFolder) {
            FolderEditorView(mode: .add) { name in
                folderID = viewModel.addFolder(name: name)
            }
        }
    }
}
