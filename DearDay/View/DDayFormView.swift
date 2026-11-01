//
//  DDayFormView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/5/26.
//

import SwiftUI
import PhotosUI
import RealmSwift

/// 디데이 추가·수정 화면이 함께 쓰는 입력 폼. 두 화면은 처음 값과 저장 동작만 다르다.
struct DDayFormView: View {
    enum Mode {
        /// 새 디데이 추가 — 폴더 화면에서 추가하면 그 폴더가 미리 선택된다.
        case add(type: DDayType, folderID: String?)
        /// 기존 디데이 수정
        case edit(DDayItem)
    }

    let mode: Mode
    @ObservedObject var viewModel: DDayViewModel

    @State private var type: DDayType
    @State private var title: String
    @State private var selectedDate: Date
    @State private var isLunarDate: Bool
    @State private var startFromDayOne: Bool
    @State private var isRepeatOn: Bool
    @State private var repeatType: RepeatType
    @State private var folderID: String?

    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var editedImage: UIImage?

    @State private var isPresentedImageEditorView = false
    @State private var isPresentedErrorAlert = false
    @State private var alertMessage = ""

    @Environment(\.dismiss) private var dismiss
    @FocusState private var isTitleFieldFocused: Bool

    init(mode: Mode, viewModel: DDayViewModel) {
        self.mode = mode
        self.viewModel = viewModel
        switch mode {
        case .add(let type, let folderID):
            _type = State(initialValue: type)
            _title = State(initialValue: "")
            _selectedDate = State(initialValue: Date())
            _isLunarDate = State(initialValue: false)
            _startFromDayOne = State(initialValue: false)
            _isRepeatOn = State(initialValue: false)
            _repeatType = State(initialValue: .none)
            _folderID = State(initialValue: folderID)
        case .edit(let item):
            _type = State(initialValue: item.type)
            _title = State(initialValue: item.title)
            _selectedDate = State(initialValue: item.date)
            _isLunarDate = State(initialValue: item.isLunarDate)
            _startFromDayOne = State(initialValue: item.startFromDayOne)
            _isRepeatOn = State(initialValue: item.repeatType != .none)
            _repeatType = State(initialValue: item.repeatType)
            _folderID = State(initialValue: item.folderID)
            let image = viewModel.dDayImage[item.pk] ?? nil
            _selectedImage = State(initialValue: image)
            _editedImage = State(initialValue: image)
        }
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                titleSection
                    .listRowBackground(Color.ds(.surface))
                folderSection
                    .listRowBackground(Color.ds(.surface))
                dateSection
                optionSection
                    .listRowBackground(Color.ds(.surface))
                imageSection
                    .listRowBackground(Color.ds(.surface))
            }
            .scrollContentBackground(.hidden)
            .dsBackground(.groupedBackground)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        validateAndSave()
                    } label: {
                        Text(isEditing ? "수정" : "추가")
                            .dsForeground(.textSecondary)
                    }
                }
            }
            .fullScreenCover(isPresented: $isPresentedImageEditorView) {
                ImageEditorView(
                    selectedImage: selectedImage,
                    onComplete: { editedImage in
                        self.selectedImage = nil
                        self.editedImage = editedImage
                        isPresentedImageEditorView = false
                    },
                    onCancel: {
                        self.selectedImage = nil
                        isPresentedImageEditorView = false
                    }
                )
            }
            .alert(isPresented: $isPresentedErrorAlert) {
                Alert(title: Text("오류"), message: Text(alertMessage), dismissButton: .default(Text("확인")))
            }
            .task {
                // 수정 화면은 음력 날짜의 양력 변환 결과를 다시 받아 둔다.
                if isEditing, isLunarDate {
                    viewModel.updateLunarDate(lunarDate: selectedDate)
                }
            }
            .onChange(of: selectedItem) { newItem in
                Task {
                    await loadImage(from: newItem)
                }
            }
            .dsBackground(.background)
        }
    }
}

private extension DDayFormView {
    // MARK: - 제목 섹션
    var titleSection: some View {
        Section {
            TextField("제목을 입력하세요", text: $title)
                .multilineTextAlignment(.center)
                .focused($isTitleFieldFocused)
        }
    }

    // MARK: - 폴더 섹션
    var folderSection: some View {
        Section {
            FolderPickerRow(folderID: $folderID, viewModel: viewModel)
        }
    }

    // MARK: - 날짜 섹션
    var dateSection: some View {
        Section {
            Text("\(DateFormatterManager.shared.formatDate(selectedDate))\(isLunarDate ? " (음력)" : "")")
                .asFormDate()

            if isLunarDate, let solarDate = viewModel.solarDate {
                Text("\(DateFormatterManager.shared.formatDate(solarDate)) (양력)")
                    .asFormConvertedDate()
            } else if isLunarDate, let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .asFormConvertedDate()
            }

            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .onChange(of: selectedDate) { newDate in
                    if isLunarDate {
                        viewModel.updateLunarDate(lunarDate: newDate)
                    }
                }
        }
        .listRowSeparatorTint(.clear)
        .listRowBackground(Color.clear)
    }

    // MARK: - 옵션 섹션
    var optionSection: some View {
        Section {
            Toggle("음력", isOn: $isLunarDate)
                .onChange(of: isLunarDate) { newValue in
                    if newValue {
                        viewModel.updateLunarDate(lunarDate: selectedDate)
                    } else {
                        viewModel.solarDate = nil
                    }
                }

            if type == .dDay {
                Toggle("반복", isOn: $isRepeatOn)
                    .onChange(of: isRepeatOn) { newValue in
                        repeatType = newValue ? .year : .none
                    }
            }

            if isRepeatOn {
                Picker("반복 조건", selection: $repeatType) {
                    Text("매년").tag(RepeatType.year)
                    Text("매월").tag(RepeatType.month)
                }
            }
        }
    }

    // MARK: - 이미지 섹션
    var imageSection: some View {
        Section {
            PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                HStack {
                    Text("이미지 선택")
                    Spacer()
                    Image(systemName: "plus")
                        .dsFont(.title3)
                }
                .dsForeground(.textPrimary)
            }

            if let editedImage {
                Image(uiImage: editedImage)
                    .resizable()
                    .scaledToFit()

                Button {
                    self.editedImage = nil
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("이미지 삭제")
                    }
                    .dsForeground(.destructive)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    // MARK: - 유효성 검사 및 저장
    func validateAndSave() {
        if title.isEmpty {
            alertMessage = "제목을 입력하세요."
            isPresentedErrorAlert = true
            return
        }

        if isLunarDate && viewModel.solarDate == nil,
           let errorMessage = viewModel.errorMessage {
            alertMessage = errorMessage
            isPresentedErrorAlert = true
            return
        }

        let dDay = DDay(
            type: type,
            title: title,
            date: selectedDate,
            isLunarDate: isLunarDate,
            convertedSolarDateFromLunar: viewModel.solarDate,
            startFromDayOne: startFromDayOne,
            isRepeatOn: isRepeatOn,
            repeatType: repeatType,
            folderID: folderID.flatMap { try? ObjectId(string: $0) }
        )

        switch mode {
        case .add:
            viewModel.addDDay(dDay: dDay, image: editedImage)
        case .edit(let item):
            viewModel.editDDay(dDayItem: item, updatedDDay: dDay, image: editedImage)
        }
        dismiss()
    }

    // MARK: - 이미지 불러오기
    func loadImage(from item: PhotosPickerItem?) async {
        guard let item else { return }
        selectedImage = await item.loadDownsampledImage()
        if selectedImage != nil {
            isPresentedImageEditorView = true
        }
        selectedItem = nil
    }
}

/// 새 디데이 추가 화면
struct AddDDayView: View {
    @EnvironmentObject var viewModel: DDayViewModel
    var type: DDayType = .dDay
    var folderID: String? = nil

    var body: some View {
        DDayFormView(mode: .add(type: type, folderID: folderID), viewModel: viewModel)
    }
}

/// 디데이 수정 화면
struct EditDDayView: View {
    let dDayItem: DDayItem
    @ObservedObject var viewModel: DDayViewModel

    var body: some View {
        DDayFormView(mode: .edit(dDayItem), viewModel: viewModel)
    }
}
