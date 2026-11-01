//
//  PhotoSlotEditorView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/1/26.
//

import SwiftUI
import PhotosUI

/// 사진이 칸 안에 어떻게 담기는지: 자르기 비율(선택), 기본 꽉 채우기 위에 얹는 확대, 위치 이동.
/// 위치는 칸 크기에 대한 비율이라 작은 편집기 틀, 시트 미리보기, 실제 공유 이미지에서 모두 똑같이 그려진다.
struct PhotoAdjustment: Equatable {
    static let maxScale: CGFloat = 4

    /// 디데이 사진을 처음 등록할 때 `ImageEditorView`가 제공하는 것과 같은 비율 (세로 기준). "원본"은 없다.
    static let presets: [(name: String, size: CGSize)] = [
        ("1:1", CGSize(width: 1, height: 1)),
        ("2:3", CGSize(width: 2, height: 3)),
        ("3:4", CGSize(width: 3, height: 4)),
        ("4:5", CGSize(width: 4, height: 5)),
        ("5:7", CGSize(width: 5, height: 7)),
    ]

    /// `ratio`(가로 x 세로)에 해당하는 프리셋 인덱스 (방향 무관)
    static func presetIndex(of ratio: CGSize) -> Int? {
        let value = max(ratio.width, ratio.height) / max(min(ratio.width, ratio.height), 0.0001)
        return presets.firstIndex { abs($0.size.height / $0.size.width - value) < 0.01 }
    }

    /// 사진 비율에 가장 가까운 프리셋 (방향 유지). 아직 비율을 고르지 않은 사진에 쓴다 —
    /// 파노라마처럼 극단적인 비율이 템플릿을 망가뜨리지 않게 한다.
    static func nearestPreset(to imageSize: CGSize) -> CGSize {
        let portrait = imageSize.height >= imageSize.width
        let value = max(imageSize.width, imageSize.height) / max(min(imageSize.width, imageSize.height), 1)
        let best = presets.min { abs($0.size.height / $0.size.width - value) < abs($1.size.height / $1.size.width - value) }!.size
        return portrait ? best : CGSize(width: best.height, height: best.width)
    }

    /// 사용자가 고른 자르기 비율 (가로 x 세로, 방향 반영). `nil`이면 사진 원본 비율을 쓴다.
    /// 사진 비율을 따르는 틀에만 적용되고, 틀이 고정된 템플릿은 무시한다.
    var aspectRatio: CGSize?
    var scale: CGFloat = 1
    var offset: CGSize = .zero

    /// `image`를 담는 칸의 비율 (가로 / 세로): 고른 자르기 비율, 없으면 사진 원본 비율
    func slotAspect(for image: UIImage) -> CGFloat {
        if let aspectRatio { return aspectRatio.width / max(aspectRatio.height, 1) }
        return image.size.width / max(image.size.height, 1)
    }

    /// 사진이 항상 칸을 가득 덮도록 보정한다 — 꽉 채우기보다 작게 축소하거나, 빈 가장자리가 보일 만큼
    /// 이동하지 못하게 한다.
    func clamped(imageSize: CGSize, slotSize: CGSize) -> PhotoAdjustment {
        let scale = min(max(scale, 1), Self.maxScale)
        let fill = Self.fillSize(imageSize: imageSize, slotSize: slotSize)
        let maxX = max((fill.width * scale - slotSize.width) / 2, 0) / slotSize.width
        let maxY = max((fill.height * scale - slotSize.height) / 2, 0) / slotSize.height
        return PhotoAdjustment(
            aspectRatio: aspectRatio,
            scale: scale,
            offset: CGSize(
                width: min(max(offset.width, -maxX), maxX),
                height: min(max(offset.height, -maxY), maxY)
            )
        )
    }

    /// 배율 1일 때 사진을 칸에 꽉 채운 크기
    static func fillSize(imageSize: CGSize, slotSize: CGSize) -> CGSize {
        let imageRatio = imageSize.width / max(imageSize.height, 1)
        let slotRatio = slotSize.width / max(slotSize.height, 1)
        if imageRatio > slotRatio {
            return CGSize(width: slotSize.height * imageRatio, height: slotSize.height)
        }
        return CGSize(width: slotSize.width, height: slotSize.width / imageRatio)
    }
}

/// `slotSize`에 꽉 채운 뒤 `adjustment`만큼 확대/이동하고 칸 밖은 잘라낸 사진. 기하 변환만 써서
/// `ImageRenderer`도 똑같이 그린다. 확대/위치는 틀 모양이 다른 템플릿끼리도 공유되므로(예: 11의 하트와
/// 09의 사진) 여기서 이 칸에 맞게 보정한다 — 사진이 항상 틀을 가득 덮는다.
struct AdjustedSlotPhoto: View {
    let image: UIImage
    let slotSize: CGSize
    var adjustment = PhotoAdjustment()
    var grayscale = false

    var body: some View {
        let adjustment = adjustment.clamped(imageSize: image.size, slotSize: slotSize)
        return Image(uiImage: grayscale ? image.grayscaled() : image)
            .resizable()
            .scaledToFill()
            .frame(width: slotSize.width, height: slotSize.height)
            .scaleEffect(adjustment.scale)
            .offset(x: adjustment.offset.width * slotSize.width, y: adjustment.offset.height * slotSize.height)
            .frame(width: slotSize.width, height: slotSize.height)
            .clipped()
    }
}

/// 템플릿 미리보기에서 사진 칸(인덱스) 탭을 알려, 시트가 사진 편집기를 열 수 있게 한다.
/// 공유 이미지를 렌더링할 때는 설정하지 않으므로 결과 이미지에는 영향이 없다.
private struct ShareSlotTapActionKey: EnvironmentKey {
    static let defaultValue: ((Int) -> Void)? = nil
}

extension EnvironmentValues {
    var shareSlotTapAction: ((Int) -> Void)? {
        get { self[ShareSlotTapActionKey.self] }
        set { self[ShareSlotTapActionKey.self] = newValue }
    }
}

private struct ShareSlotTappable: ViewModifier {
    let slot: Int
    @Environment(\.shareSlotTapAction) private var tapAction

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture { tapAction?(slot) }
    }
}

extension View {
    /// 이 뷰를 사진 칸 `slot`으로 표시한다: 시트 미리보기에서 탭하면 사진 편집기가 열린다.
    func shareSlotTappable(_ slot: Int) -> some View {
        modifier(ShareSlotTappable(slot: slot))
    }
}

/// 사진 원본(또는 사용자가 고른) 비율 그대로 `scaledToFit`처럼, 주어진 너비에 맞춰 보여주고 확대/위치를
/// 적용한다. 고정된 틀이 아니라 레이아웃이 사진 크기를 정하는 곳에서 쓴다.
struct FlexibleAdjustedPhoto: View {
    let image: UIImage
    var adjustment = PhotoAdjustment()
    var grayscale = false

    var body: some View {
        Color.clear
            .aspectRatio(adjustment.slotAspect(for: image), contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    AdjustedSlotPhoto(image: image, slotSize: geometry.size, adjustment: adjustment, grayscale: grayscale)
                }
            }
    }
}

/// 사진 칸 하나를 편집한다: 드래그로 위치 이동, 핀치로 확대, 자르기 비율 선택(`ImageEditorView`와 같은
/// 비율), 다른 사진으로 교체, 템플릿 사진의 컬러/흑백 전환.
struct PhotoSlotEditorView: View {
    /// "1번" etc. for multi-photo templates; `nil` when the template has a single photo.
    var slotNumber: Int? = nil
    /// 칸의 가로 / 세로 비율 — 편집기 틀을 템플릿의 자르기와 정확히 맞추기 위함. `nil`이면 칸이 사진
    /// 비율을 따르므로(대부분의 템플릿) 현재 사진 비율을 쓴다.
    let fixedAspect: CGFloat?
    @Binding var grayscale: Bool
    @Binding var image: UIImage?
    @Binding var adjustment: PhotoAdjustment

    @Environment(\.dismiss) private var dismiss
    @State private var gestureStart: PhotoAdjustment?
    @State private var pickedItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                slotFrame
                    .padding(.horizontal, 20)

                if image != nil {
                    Text("드래그해서 위치를, 두 손가락으로 크기를 조절하세요")
                        .dsFont(.footnote)
                        .dsForeground(.textSecondary)

                    Picker("색상", selection: $grayscale) {
                        Text("컬러").tag(false)
                        Text("흑백").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)

                    if fixedAspect == nil {
                        ratioControls
                    }
                }

                PhotosPicker(selection: $pickedItem, matching: .images, photoLibrary: .shared()) {
                    Label(image == nil ? "사진 선택" : "사진 변경", systemImage: "photo")
                }

                if image != nil {
                    // 공유 이미지에서만 사진을 숨긴다 — 디데이에 저장된 사진은 그대로이고,
                    // 위의 사진 선택으로 다시 넣을 수 있다.
                    Button(role: .destructive) {
                        image = nil
                        adjustment = PhotoAdjustment(aspectRatio: adjustment.aspectRatio)
                    } label: {
                        Label("사진 제거", systemImage: "trash")
                            .dsForeground(.destructive)
                    }
                }

                Spacer()
            }
            .padding(.top, 20)
            .frame(maxWidth: .infinity)
            .background(Color.ds(.groupedBackground).ignoresSafeArea())
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("초기화") { adjustment = PhotoAdjustment() }
                        .disabled(adjustment.scale == 1 && adjustment.offset == .zero && image == nil)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("완료") { dismiss() }
                }
            }
            .dsTint(.textPrimary)
            .onChange(of: pickedItem) { item in
                guard let item else { return }
                Task {
                    if let picked = await item.loadDownsampledImage() {
                        image = picked
                        // 고른 자르기 비율은 유지하고, 새 사진에 맞게 위치만 초기화한다.
                        adjustment = PhotoAdjustment(aspectRatio: adjustment.aspectRatio)
                    }
                    pickedItem = nil
                }
            }
        }
    }

    /// "사진 추가" until there's a photo in the slot, then "사진 편집".
    private var navigationTitle: String {
        let action = image == nil ? "사진 추가" : "사진 편집"
        return slotNumber.map { "\($0)번 \(action)" } ?? action
    }

    private var slotAspect: CGFloat {
        if let fixedAspect { return fixedAspect }
        guard let image else { return 1 }
        return adjustment.slotAspect(for: image)
    }

    // MARK: - 비율

    /// 지금 자르기 비율에 해당하는 프리셋 인덱스 (방향 무관)
    private var selectedRatioIndex: Int? {
        guard let ratio = adjustment.aspectRatio else { return nil }
        return PhotoAdjustment.presetIndex(of: ratio)
    }

    private var isPortrait: Bool {
        guard let ratio = adjustment.aspectRatio else { return true }
        return ratio.height >= ratio.width
    }

    private var ratioControls: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                // 디데이 사진을 처음 등록할 때처럼 "원본" 없이 정해진 비율 중에서만 고른다.
                ForEach(PhotoAdjustment.presets.indices, id: \.self) { index in
                    ratioButton(PhotoAdjustment.presets[index].name, isSelected: selectedRatioIndex == index) {
                        setAspectRatio(PhotoAdjustment.presets[index].size, portrait: isPortrait)
                    }
                }
            }

            // `ImageEditorView`처럼 정사각형이 아닌 비율에서만 방향을 고를 수 있다.
            if let index = selectedRatioIndex, index != 0 {
                HStack(spacing: 16) {
                    Button {
                        setAspectRatio(PhotoAdjustment.presets[index].size, portrait: true)
                    } label: {
                        Image(systemName: isPortrait ? "checkmark.rectangle.portrait" : "rectangle.portrait")
                            .dsFont(.title2)
                            .dsForeground(isPortrait ? .selection : .textTertiary)
                    }
                    Button {
                        setAspectRatio(PhotoAdjustment.presets[index].size, portrait: false)
                    } label: {
                        Image(systemName: !isPortrait ? "checkmark.rectangle" : "rectangle")
                            .dsFont(.title2)
                            .dsForeground(!isPortrait ? .selection : .textTertiary)
                    }
                }
            }
        }
    }

    private func ratioButton(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .dsFont(.callout)
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .dsForeground(isSelected ? .selection : .textSecondary)
        }
    }

    /// 자르기 틀이 바뀌면 이전 확대/위치가 맞지 않으니 함께 초기화한다.
    private func setAspectRatio(_ size: CGSize, portrait: Bool = true) {
        let oriented = portrait ? size : CGSize(width: size.height, height: size.width)
        guard oriented != adjustment.aspectRatio else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            adjustment = PhotoAdjustment(aspectRatio: oriented)
        }
    }

    private var slotFrame: some View {
        // 오버레이는 높이 제한보다 먼저, 비율 박스 자체에 붙여야 한다: `.frame(maxHeight:)`는 공간이 있으면
        // 항상 360을 다 차지해서, 그 뒤에 붙인 오버레이는 가로 비율을 모두 무시했다
        // (높이 제한에 걸리는 세로 비율만 제대로 보였다).
        Color.clear
            .aspectRatio(slotAspect, contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    if let image {
                        AdjustedSlotPhoto(image: image, slotSize: geometry.size, adjustment: adjustment, grayscale: grayscale)
                            // `ImageEditorView`처럼 드래그/핀치하는 동안 3분할 그리드를 보여준다.
                            .overlay {
                                if gestureStart != nil {
                                    GridOverlay()
                                        .transition(.opacity)
                                }
                            }
                            .animation(.easeInOut(duration: 0.15), value: gestureStart != nil)
                            .contentShape(Rectangle())
                            .gesture(adjustGesture(image: image, slotSize: geometry.size))
                    } else {
                        emptySlotPrompt
                    }
                }
            }
            .frame(maxHeight: 360)
    }

    /// 사진을 고르기 전에 보여주는 회색 박스. 탭하면 사진 보관함이 바로 열린다.
    private var emptySlotPrompt: some View {
        PhotosPicker(selection: $pickedItem, matching: .images, photoLibrary: .shared()) {
            ZStack {
                Color.ds(.placeholder)
                VStack(spacing: 10) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .dsFont(.pretendard(34))
                    Text("사진을 선택해주세요")
                        .dsFont(.callout)
                }
                .dsForeground(.textSecondary)
            }
        }
    }

    private func adjustGesture(image: UIImage, slotSize: CGSize) -> some Gesture {
        SimultaneousGesture(DragGesture(minimumDistance: 0), MagnificationGesture())
            .onChanged { value in
                let start = gestureStart ?? adjustment
                if gestureStart == nil { gestureStart = start }

                var next = start
                if let magnification = value.second {
                    next.scale = start.scale * magnification
                }
                if let drag = value.first {
                    next.offset = CGSize(
                        width: start.offset.width + drag.translation.width / slotSize.width,
                        height: start.offset.height + drag.translation.height / slotSize.height
                    )
                }
                adjustment = next.clamped(imageSize: image.size, slotSize: slotSize)
            }
            .onEnded { _ in gestureStart = nil }
    }
}
