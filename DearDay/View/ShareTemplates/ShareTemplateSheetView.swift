//
//  ShareTemplateSheetView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 템플릿 선택 시트. 스와이프(±24pt 기준)나 하단 칩으로 템플릿을 미리 보고, "스토리에 공유"를 누르면
/// 선택한 템플릿을 (배경 없이 콘텐츠만) 렌더링해 기존 인스타그램 스토리 공유 흐름으로 넘긴다.
/// `selectedTemplate`은 항상 00에서 시작하고, 앱을 다시 켜면 유지되지 않는다 (제품 결정).
struct ShareTemplateSheetView: View {
    var dDayItem: DDayItem
    var dDayText: String
    var dDayImage: UIImage?
    /// 렌더링된 스티커와 그 뒤에 칠할 스토리 배경색(`#RRGGBB`)
    var onShare: (UIImage, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedTemplate: Int = 0
    @State private var dragTranslation: CGFloat = 0
    /// 템플릿별로 측정한 콘텐츠 크기. 스토리 프레임보다 큰 템플릿을 미리보기에서 잘리지 않게 줄일 때 쓴다.
    /// 템플릿별로 따로 두는 이유: 전환 크로스페이드 동안 나가는/들어오는 미리보기가 둘 다 크기를 보고하고,
    /// 00(pt 단위)과 나머지(px 단위)의 단위가 달라서 값 하나를 공유하면 미리보기 배율이 튀었다.
    @State private var previewContentSizes: [ShareTemplateKind: CGSize] = [:]
    /// 사진 편집 상태 (메인 사진, 여러 장짜리 템플릿의 칸, 확대/위치, 흑백)
    @StateObject private var photoState: SharePhotoEditState
    @State private var editingPhotoSlot: EditingPhotoSlot?
    @ObservedObject private var purchases = PurchaseManager.shared
    @State private var isPresentedPaywall = false

    private struct EditingPhotoSlot: Identifiable {
        let kind: ShareTemplateKind
        let slot: Int
        var id: String { "\(kind.rawValue)-\(slot)" }
    }

    private let ink = Color.ds(.textPrimary)
    private let subText = Color.ds(.textSecondary)
    private let divider = Color.ds(.line)
    private let sheetGround = Color.ds(.groupedBackground)
    private let swipeAnimation = Animation.timingCurve(0.22, 0.61, 0.36, 1, duration: 0.42)


    init(dDayItem: DDayItem, dDayText: String, dDayImage: UIImage?, onShare: @escaping (UIImage, String) -> Void) {
        self.dDayItem = dDayItem
        self.dDayText = dDayText
        self.dDayImage = dDayImage
        self.onShare = onShare
        _photoState = StateObject(wrappedValue: SharePhotoEditState(dDayImage: dDayImage))
    }

    private var data: ShareTemplateData {
        photoState.data(for: kind, dDayItem: dDayItem, dDayText: dDayText)
    }

    private var kind: ShareTemplateKind {
        ShareTemplateKind(rawValue: selectedTemplate) ?? .basic
    }

    /// 아직 구매하지 않은 유료 템플릿 — 미리보기와 사진 편집은 되지만 공유는 막고, 미리보기는 캡처되지 않는다.
    private func isLocked(_ kind: ShareTemplateKind) -> Bool {
        kind.isPremium && !purchases.isPremiumUnlocked
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Rectangle().fill(divider).frame(height: 2)
            metaRow
                .padding(.top, 16)
            preview
                .padding(.top, 20)
            railChips
                .padding(.top, 24)
            ctaButton
                .padding(.top, 20)
                .padding(.bottom, 20)
        }
        .padding(.horizontal, 20)
        .background(sheetGround.ignoresSafeArea())
        .sheet(item: $editingPhotoSlot) { editing in
            PhotoSlotEditorView(
                slotNumber: editing.kind.photoSlotCount > 1 ? editing.slot + 1 : nil,
                fixedAspect: editing.kind.fixedPhotoSlotAspect,
                grayscale: photoState.grayscaleBinding(for: editing.kind),
                image: Binding(
                    get: { photoState.photo(for: editing.kind, slot: editing.slot) },
                    set: { photoState.setPhoto($0, for: editing.kind, slot: editing.slot) }
                ),
                adjustment: Binding(
                    get: { photoState.adjustment(for: editing.kind, slot: editing.slot) },
                    set: { photoState.setAdjustment($0, for: editing.kind, slot: editing.slot) }
                )
            )
            .presentationDetents([.large])
        }
        .sheet(isPresented: $isPresentedPaywall) {
            PaywallView()
                .presentationDetents([.height(340)])
        }
    }

    private var topBar: some View {
        HStack {
            Button("취소") { dismiss() }
                .foregroundStyle(ink)
            Spacer()
            Text("INSTAGRAM 공유")
                .dsFont(.pretendard(11, .bold))
                .tracking(11 * 0.26)
                .foregroundStyle(ink)
            Spacer()
            // 취소 버튼과 균형을 맞춰 제목을 가운데 두기 위한 자리. 높이를 0으로 고정한다 — 그냥 두면
            // `Color.clear`가 세로로 늘어나 시트의 남는 높이를 다 차지했다.
            Color.clear.frame(width: 32, height: 0)
        }
        .padding(.top, 28)
        .padding(.bottom, 14)
    }

    private var metaRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(kind.englishName)
                .dsFont(.pretendard(15, .bold))
                .tracking(15 * 0.08)
                .foregroundStyle(ink)
            Spacer()
            photoSlotMenu
                .padding(.trailing, 12)
            Text(String(format: "%02d / %02d", selectedTemplate + 1, ShareTemplateKind.allCases.count))
                .dsFont(.pretendard(10))
                .foregroundStyle(subText)
        }
    }

    private var photoSlotMenu: some View {
        Menu {
            if kind.photoSlotCount > 1 {
                ForEach(0..<kind.photoSlotCount, id: \.self) { slot in
                    Button("\(slot + 1)번 \(photoActionTitle(forSlot: slot))") { editingPhotoSlot = EditingPhotoSlot(kind: kind, slot: slot) }
                }
            } else {
                Button(photoActionTitle(forSlot: 0)) { editingPhotoSlot = EditingPhotoSlot(kind: kind, slot: 0) }
            }
            Toggle("흑백", isOn: photoState.grayscaleBinding(for: kind))
            if photoState.hasEdits {
                Button("원래대로 되돌리기", role: .destructive) { photoState.reset() }
            }
        } label: {
            Text(hasAnyPhoto ? "사진 편집" : "사진 추가")
                .dsFont(.pretendard(11, .bold))
                .foregroundStyle(ink)
                .padding(.vertical, 5)
                .padding(.horizontal, 10)
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(divider, lineWidth: 1))
        }
    }

    /// 사진이 없는 칸은 "사진 추가", 사진이 있으면 "사진 편집"
    private func photoActionTitle(forSlot slot: Int) -> String {
        data.photo(forSlot: slot) == nil ? "사진 추가" : "사진 편집"
    }

    private var hasAnyPhoto: Bool {
        (0..<kind.photoSlotCount).contains { data.photo(forSlot: $0) != nil }
    }

    /// 시트에서 유일하게 크기가 변하는 부분: 위아래 고정 영역을 뺀 남은 공간만큼 커지는 9:16 스토리 틀.
    /// 다른 줄은 모두 높이가 고정이라 남는 높이가 상단 바나 공유 버튼을 늘리지 않는다.
    private var preview: some View {
        GeometryReader { geometry in
            let storyAspect = ShareCanvas.width / ShareCanvas.height
            let width = min(geometry.size.width, geometry.size.height * storyAspect)
            previewFrame(width: width, height: width / storyAspect)
                .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    @ViewBuilder
    private func previewFrame(width previewWidth: CGFloat, height previewHeight: CGFloat) -> some View {
        if isLocked(kind) {
            // 캡처하면 미리보기가 빠지고 뒤의 검은 바탕만 찍힌다 (넷플릭스처럼).
            // 스와이프와 사진 칸 탭도 보호된 뷰 안에서 처리된다.
            // 스와이프할 때는 미리보기 안쪽이 아니라 검은 바탕까지 통째로 움직여야 바탕이 드러나지 않는다.
            CaptureProtectedView {
                previewContent(width: previewWidth, height: previewHeight, movesWithDrag: false)
            }
            .frame(width: previewWidth, height: previewHeight)
            .background(Color.ds(.template(.black)).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)))
            .overlay(alignment: .topTrailing) { lockBadge.padding(10) }
            .offset(x: dragTranslation)
        } else {
            previewContent(width: previewWidth, height: previewHeight)
        }
    }

    private var lockBadge: some View {
        Image(systemName: "lock.fill")
            .dsFont(.pretendard(12, .bold))
            .dsForeground(.onButtonPrimary)
            .padding(8)
            .background(Circle().fill(Color.ds(.buttonPrimary).opacity(0.85)))
            .allowsHitTesting(false)
            .accessibilityLabel("유료 템플릿")
    }

    /// - Parameter movesWithDrag: 스와이프 중 미리보기를 손가락을 따라 옮길지. 잠긴 미리보기는 바깥에서
    ///   바탕과 함께 옮기므로 `false`.
    private func previewContent(width previewWidth: CGFloat, height previewHeight: CGFloat, movesWithDrag: Bool = true) -> some View {
        let canvas = kind.layoutCanvasSize
        let scale = previewWidth / canvas.width
        let previewKind = kind
        let contentSize = previewContentSizes[previewKind]
        // 인스타그램은 너무 큰 스티커를 스토리 안에 맞춰 줄인다 — 잘라내지 않고 똑같이 따라 한다.
        // `renderImage`와 같은 박스 맞춤 배율을 써서 미리보기와 실제 공유 결과가 같게 한다.
        let fitScale = contentSize.map {
            ShareCanvas.fitScale(
                forContentSize: CGSize(width: $0.width * previewKind.renderScale, height: $0.height * previewKind.renderScale),
                in: previewKind.contentBox
            )
        } ?? 1

        return previewKind.view(data: data)
            .environment(\.shareSlotTapAction) { slot in editingPhotoSlot = EditingPhotoSlot(kind: previewKind, slot: slot) }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
                guard size.width > 0, size.height > 0 else { return }
                previewContentSizes[previewKind] = size
            }
            .scaleEffect(fitScale)
            // 첫 측정 전에는 숨겨서, 큰 템플릿이 잘린 채로 한 번 번쩍이지 않게 한다.
            .opacity(contentSize == nil ? 0 : 1)
            .frame(width: canvas.width, height: canvas.height)
            .scaleEffect(scale)
            .frame(width: previewWidth, height: previewHeight)
            // 템플릿마다 캔버스 크기/배율이 달라(00은 pt 단위) 전환을 애니메이션하면 틀이 크게 일그러진다
            // — 대신 미리보기 전체를 크로스페이드로 바꾼다.
            .id(selectedTemplate)
            .transition(.opacity)
            // 스티커가 올라갈 스토리 배경
            .background(kind.storyBackgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(divider, lineWidth: 1.5))
            .offset(x: movesWithDrag ? dragTranslation : 0)
            .gesture(
                // 잠긴 미리보기는 뷰 자체가 손가락을 따라 움직이므로, 이동 거리는 화면 기준으로 잰다.
                DragGesture(coordinateSpace: .global)
                    .onChanged { value in dragTranslation = value.translation.width }
                    .onEnded { value in
                        let threshold: CGFloat = 24
                        withAnimation(swipeAnimation) {
                            if value.translation.width < -threshold {
                                goToNext()
                            } else if value.translation.width > threshold {
                                goToPrevious()
                            }
                            dragTranslation = 0
                        }
                    }
            )
    }

    /// 템플릿이 많아 한 줄에 다 들어가지 않으므로 2줄 그리드로 보여준다.
    private var railChips: some View {
        let columns = Int((Double(ShareTemplateKind.allCases.count) / 2).rounded(.up))
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: columns), spacing: 6) {
            chips
        }
    }

    private var chips: some View {
        Group {
            ForEach(ShareTemplateKind.allCases) { chip in
                let isSelected = chip.rawValue == selectedTemplate
                Button {
                    withAnimation(swipeAnimation) { selectedTemplate = chip.rawValue }
                } label: {
                    HStack(spacing: 2) {
                        Text(chip.chipTitle)
                            .tracking(10 * 0.12)
                        if isLocked(chip) {
                            Image(systemName: "lock.fill")
                                .dsFont(.pretendard(7))
                        }
                    }
                        .dsFont(.pretendard(10))
                        .foregroundStyle(isSelected ? Color.ds(.onButtonPrimary) : subText)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(isSelected ? Color.ds(.buttonPrimary) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(isSelected ? Color.clear : divider, lineWidth: 1.5)
                        )
                }
                // 번호만으로는 어떤 템플릿인지 알 수 없으니 VoiceOver에는 영문 이름을 읽어 준다.
                .accessibilityLabel("\(chip.chipTitle)번 \(chip.englishName) 템플릿\(isLocked(chip) ? ", 잠김" : "")")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }

    private var ctaButton: some View {
        Button {
            share()
        } label: {
            HStack {
                Text(isLocked(kind) ? "잠금 해제하고 공유" : "스토리에 공유")
                    .dsFont(.pretendard(15, .bold))
                Spacer()
                if isLocked(kind) {
                    Image(systemName: "lock.fill")
                        .dsFont(.pretendard(13, .bold))
                }
            }
            .padding(.vertical, 18)
            .padding(.horizontal, 24)
            .dsForeground(.onButtonPrimary)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ds(.buttonPrimary)))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func goToNext() {
        guard selectedTemplate < ShareTemplateKind.allCases.count - 1 else { return }
        selectedTemplate += 1
    }

    private func goToPrevious() {
        guard selectedTemplate > 0 else { return }
        selectedTemplate -= 1
    }

    private func share() {
        guard !isLocked(kind) else {
            isPresentedPaywall = true
            return
        }
        guard let image = kind.renderImage(data: data) else { return }
        dismiss()
        onShare(image, "#\(kind.storyBackgroundHex)")
    }
}

#Preview {
    ShareTemplateSheetView(dDayItem: .preview, dDayText: "+116", dDayImage: nil, onShare: { _, _ in })
}
