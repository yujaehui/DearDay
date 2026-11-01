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
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.dDayItems.isEmpty {
                    DDayEmptyView()
                } else {
                    DDayListView()
                    .listStyle(.grouped)
                }
                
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
        }
        .dsTint(.textSecondary)
    }
}

private extension DDayView {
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
                        }
                    }
                }
            } else {
                ForEach(viewModel.sortedDDayItems, id: \.pk) { dDayItem in
                    NavigationLink(destination: DDayDetailView(dDayItem: dDayItem, viewModel: viewModel)) {
                        DDayCardView(dDayItem: dDayItem, dDayText: viewModel.dDayText[dDayItem.pk] ?? "")
                    }
                    .listRowBackground(Color.ds(.surface))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .dsBackground(.groupedBackground)
        .onReceive(NetworkMonitor.shared.$isConnected) { isConnected in
            print(isConnected)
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
            Button {
                isPresentedSelectDDayTypeAlertView.toggle()
            } label: {
                Image(systemName: "plus")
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
        } label: {
            Image(systemName: "ellipsis")
                .dsForeground(.textSecondary)
                .rotationEffect(.degrees(90))
        }
    }
}
