//
//  DDayView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/14/24.
//

import SwiftUI

struct DDayView: View {
    @StateObject private var viewModel = DDayViewModel(repository: DDayRepository(), apiService: APIService())
    
    @State private var isPresentedSelectDDayTypeAlertView: Bool = false
    @State private var navigateToAddDDayView: Bool = false
    @State private var selectedDDayType: DDayType = .dDay
    @State private var selectedTab: MainTab = .dDay
    @State private var isPresentedAddFolder = false
    @State private var isPresentedFontLicense = false
    @State private var restoreAlertMessage: String?
    @Namespace private var tabIndicator

    /// 메인 화면 상단 탭
    enum MainTab: String, CaseIterable {
        case dDay = "디데이"
        case folder = "폴더"
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    MainTabBar()

                    TabView(selection: $selectedTab) {
                        Group {
                            if !viewModel.dDayItems.isEmpty {
                                DDayListView()
                                    .listStyle(.grouped)
                            } else {
                                DDayEmptyView()
                            }
                        }
                        .tag(MainTab.dDay)

                        FolderListView(viewModel: viewModel) { isPresentedAddFolder = true }
                            .tag(MainTab.folder)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
                .dsBackground(.groupedBackground)
                
                if isPresentedSelectDDayTypeAlertView {
                    SelectDDayTypeAlertView(
                        isPresentedSelectDDayTypeAlertView: $isPresentedSelectDDayTypeAlertView,
                        selectedDDayType: $selectedDDayType,
                        navigateToAddDDayView: $navigateToAddDDayView
                    )
                }
            }
            .navigationTitle("")
            .navigationDestination(isPresented: $navigateToAddDDayView) {
                AddDDayView(type: selectedDDayType)
                    .environmentObject(viewModel)
            }
            .toolbar { 
                ToolbarContent()
            }
            .sheet(isPresented: $isPresentedAddFolder) {
                FolderEditorView(mode: .add) { name in
                    viewModel.addFolder(name: name)
                }
            }
            .sheet(isPresented: $isPresentedFontLicense) {
                FontLicenseView()
            }
            .alert(
                "구매 복원",
                isPresented: Binding(get: { restoreAlertMessage != nil }, set: { if !$0 { restoreAlertMessage = nil } })
            ) {
                Button("확인", role: .cancel) {}
            } message: {
                Text(restoreAlertMessage ?? "")
            }
        }
        .dsTint(.textSecondary)
    }
}

private extension DDayView {
    /// 디데이 / 폴더 탭. 선택된 탭 아래에 밑줄이 따라 움직인다.
    func MainTabBar() -> some View {
        HStack(spacing: 24) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedTab = tab }
                } label: {
                    VStack(spacing: 6) {
                        Text(tab.rawValue)
                            .dsFont(isSelected ? .calloutBold : .callout)
                            .dsForeground(isSelected ? .textPrimary : .textTertiary)
                        ZStack {
                            Capsule().fill(Color.clear).frame(height: 2)
                            if isSelected {
                                Capsule()
                                    .fill(Color.ds(.textPrimary))
                                    .frame(height: 2)
                                    .matchedGeometryEffect(id: "tabIndicator", in: tabIndicator)
                            }
                        }
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .dsBackground(.groupedBackground)
    }

    @ViewBuilder
    func DDayEmptyView() -> some View {
        VStack(spacing: 10) {
            Text("기억하고 싶은 순간을 기록하세요.")
                .dsForeground(.textSecondary)
                .dsFont(.title3)
            Text("상단의 + 버튼을 눌러 D-DAY를 추가할 수 있습니다.")
                .dsForeground(.textTertiary)
                .dsFont(.caption)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsBackground(.groupedBackground)
    }
    
    @ViewBuilder
    func DDayListView() -> some View {
        List {
            if viewModel.isGrouped {
                ForEach(viewModel.sortedAndGroupedDDayItems, id: \.key) { group in
                    Section(header: Text(group.key.rawValue).dsText(.footnote, .textSecondary)) {
                        ForEach(group.value, id: \.pk) { dDayItem in
                            NavigationLink(destination: DDayDetailView(dDayItem: dDayItem, viewModel: viewModel)) {
                                DDayCardView(dDayItem: dDayItem, dDayText: viewModel.dDayText[dDayItem.pk] ?? "")
                            }
                            .listRowBackground(Color.ds(.surface))
                            .contextMenu { MoveToFolderMenu(dDayItem: dDayItem, viewModel: viewModel) }
                        }
                    }
                }
            } else {
                ForEach(viewModel.sortedDDayItems, id: \.pk) { dDayItem in
                    NavigationLink(destination: DDayDetailView(dDayItem: dDayItem, viewModel: viewModel)) {
                        DDayCardView(dDayItem: dDayItem, dDayText: viewModel.dDayText[dDayItem.pk] ?? "")
                    }
                    .listRowBackground(Color.ds(.surface))
                    .contextMenu { MoveToFolderMenu(dDayItem: dDayItem, viewModel: viewModel) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .dsBackground(.groupedBackground)
        .onReceive(NetworkMonitor.shared.$isConnected) { isConnected in
            if isConnected {
                viewModel.fetchDDay()
            }
        }
    }
    
    @ToolbarContentBuilder
    func ToolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Text("Dear Day")
                .dsForeground(.textSecondary)
                .dsFont(.headline)
                // 툴바가 커스텀 폰트 너비를 작게 잡아 "De…"로 잘리던 문제 — 글자 크기대로 자리를 잡게 한다.
                .fixedSize()
        }
        ToolbarItem(placement: .topBarTrailing) {
            // 디데이 탭에서는 디데이 추가, 폴더 탭에서는 폴더 추가
            Button {
                if selectedTab == .folder {
                    isPresentedAddFolder = true
                } else {
                    isPresentedSelectDDayTypeAlertView.toggle()
                }
            } label: {
                Image(systemName: selectedTab == .folder ? "folder.badge.plus" : "plus")
                    .dsForeground(.textSecondary)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            DDayMenu()
            .onChange(of: viewModel.selectedSortOption) { _ in
                viewModel.updateSortedAndGroupedDDays()
            }
            .onChange(of: viewModel.isGrouped) { _ in
                viewModel.updateSortedAndGroupedDDays()
            }
        }
    }
    
    private func DDayMenu() -> some View {
        Menu {
            Picker("정렬", selection: $viewModel.selectedSortOption) {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            Toggle(isOn: $viewModel.isGrouped) {
                Label("그룹화", systemImage: "rectangle.grid.1x2")
            }
            Section {
                Button {
                    isPresentedFontLicense = true
                } label: {
                    Label("폰트 라이선스", systemImage: "textformat")
                }
                Button {
                    Task { await restorePurchases() }
                } label: {
                    Label("구매 복원", systemImage: "arrow.clockwise")
                }
            }
        } label: {
            Image(systemName: "ellipsis")
                .dsForeground(.textSecondary)
                .rotationEffect(.degrees(90))
        }
    }

    /// 앱을 다시 설치했거나 기기를 바꾼 사용자가 프리미엄 템플릿을 되찾는다 (앱 심사 필수 항목).
    private func restorePurchases() async {
        do {
            try await PurchaseManager.shared.restore()
            restoreAlertMessage = PurchaseManager.shared.isPremiumUnlocked
                ? "프리미엄 템플릿을 복원했어요."
                : "이 Apple 계정으로 구매한 내역을 찾지 못했어요."
        } catch {
            restoreAlertMessage = "복원하지 못했어요. \(error.localizedDescription)"
        }
    }
}
