//
//  SharePhotoEditState.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/5/26.
//

import SwiftUI

/// 공유 시트의 사진 편집 상태. 시트가 열려 있는 동안만 유지된다.
///
/// 사진은 칸 번호로 모든 템플릿이 함께 쓴다.
/// - 1번 칸(0번 인덱스) = 메인 사진: 사진이 한 장인 모든 템플릿과 여러 장짜리 템플릿의 1번 칸이 보여준다.
/// - 2번 칸부터: 여러 장짜리 템플릿(02·03·04·12)끼리만 공유한다. 예를 들어 03의 2번 사진을 바꾸면
///   02·04·12의 2번 칸도 바뀌고, 사진이 한 장인 템플릿은 그대로다.
///
/// 고르지 않은 칸은 디데이에 저장된 사진을 보여준다.
@MainActor
final class SharePhotoEditState: ObservableObject {
    /// 디데이에 저장된 사진
    let dDayImage: UIImage?

    /// 칸 번호별로 사용자가 고른 사진 (0번 = 메인 사진)
    @Published private var photos: [Int: UIImage] = [:]
    /// 사용자가 비운 칸 — 디데이에 저장된 사진도 숨긴다.
    @Published private var removedSlots: Set<Int> = []
    /// 메인 사진의 자르기 비율과 확대/위치. 사진이 한 장인 모든 템플릿이 공유한다 — 한 템플릿에서 1:1로
    /// 잘라 얼굴 쪽으로 옮겨 두면 다른 템플릿에도 그대로 적용된다. 틀이 고정된 템플릿은 비율을 무시하고,
    /// 각 템플릿은 그릴 때 확대/위치를 자기 틀에 맞게 보정한다.
    @Published private var mainAdjustment = PhotoAdjustment()
    /// 여러 장짜리 템플릿의 칸별 확대/위치. 칸 모양이 템플릿마다 달라서 위치는 템플릿별로 따로 둔다.
    @Published private var slotAdjustments: [ShareTemplateKind: [Int: PhotoAdjustment]] = [:]
    /// 템플릿별 컬러/흑백 선택. 값이 없으면 템플릿 디자인 기본값을 쓴다.
    @Published private var photoGrayscale: [ShareTemplateKind: Bool] = [:]

    init(dDayImage: UIImage?) {
        self.dDayImage = dDayImage
    }

    // MARK: - 템플릿에 넘길 값

    /// 칸 상태를 `kind`가 그릴 칸별 사진으로 풀어낸다.
    func data(for kind: ShareTemplateKind, dDayItem: DDayItem, dDayText: String) -> ShareTemplateData {
        var photos: [Int: UIImage] = [:]
        var removed: Set<Int> = []
        var adjustments: [Int: PhotoAdjustment] = [:]
        for slot in 0..<kind.photoSlotCount {
            if let image = photo(for: kind, slot: slot) {
                photos[slot] = image
            } else {
                removed.insert(slot)
            }
            adjustments[slot] = adjustment(for: kind, slot: slot)
        }
        return ShareTemplateData(
            dDayItem: dDayItem, dDayText: dDayText, dDayImage: dDayImage,
            photoOverrides: photos, removedPhotoSlots: removed,
            photoAdjustments: adjustments, photoGrayscale: photoGrayscale[kind]
        )
    }

    func photo(for kind: ShareTemplateKind, slot: Int) -> UIImage? {
        if removedSlots.contains(slot) { return nil }
        return photos[slot] ?? dDayImage
    }

    func adjustment(for kind: ShareTemplateKind, slot: Int) -> PhotoAdjustment {
        guard kind.photoSlotCount > 1 else {
            // 아직 비율을 고르지 않았으면 템플릿 기본 비율(06·07·09는 4:3), 없으면 사진에 가장 가까운
            // 프리셋 비율을 쓴다 — "원본"을 고를 수 없으므로 극단적인 비율이 그대로 쓰이지 않게 한다.
            var adjustment = mainAdjustment
            if adjustment.aspectRatio == nil {
                if let ratio = kind.defaultPhotoAspectRatio {
                    adjustment.aspectRatio = ratio
                } else if let photo = photo(for: kind, slot: 0) {
                    adjustment.aspectRatio = PhotoAdjustment.nearestPreset(to: photo.size)
                }
            }
            return adjustment
        }
        if let own = slotAdjustments[kind]?[slot] { return own }
        // 1번 칸은 따로 맞추기 전까지 사진이 한 장인 템플릿의 위치를 따른다.
        return slot == 0 ? mainAdjustment : PhotoAdjustment()
    }

    /// 칸 사진이 메인 사진으로 쓰일 때의 자르기 비율 (예: 03 포토 부스의 한 칸)
    private func cutAspectRatio(for kind: ShareTemplateKind) -> CGSize? {
        kind.fixedPhotoSlotAspect.map { CGSize(width: $0, height: 1) }
    }

    // MARK: - 편집

    /// `slot`번 칸의 사진을 바꾼다. `nil`은 제거를 뜻한다 (디데이에 저장된 사진도 숨긴다).
    /// 같은 번호의 칸을 가진 모든 템플릿에 함께 적용된다.
    func setPhoto(_ newImage: UIImage?, for kind: ShareTemplateKind, slot: Int) {
        photos[slot] = newImage
        if newImage == nil {
            removedSlots.insert(slot)
        } else {
            removedSlots.remove(slot)
        }

        // 사진이 바뀌면 그 칸의 확대/위치는 모든 템플릿에서 초기화한다.
        for other in slotAdjustments.keys {
            slotAdjustments[other]?[slot] = nil
        }
        if slot == 0 {
            // 자르기 비율은 유지한다. 여러 장짜리 템플릿의 칸에서 골랐으면 그 칸 비율로 맞춘다.
            let ratio = kind.photoSlotCount > 1 ? cutAspectRatio(for: kind) : mainAdjustment.aspectRatio
            mainAdjustment = PhotoAdjustment(aspectRatio: ratio)
        }
    }

    func setAdjustment(_ newValue: PhotoAdjustment, for kind: ShareTemplateKind, slot: Int) {
        guard kind.photoSlotCount > 1 else {
            mainAdjustment = newValue
            return
        }
        slotAdjustments[kind, default: [:]][slot] = newValue

        // 1번 칸의 위치를 조정하면 사진이 한 장인 템플릿에도 칸 비율로 같이 적용된다
        // (확대/위치 값은 같은 모양의 틀에서만 같은 의미를 갖는다).
        guard slot == 0 else { return }
        mainAdjustment = PhotoAdjustment(
            aspectRatio: cutAspectRatio(for: kind),
            scale: newValue.scale,
            offset: newValue.offset
        )
    }

    // MARK: - 컬러/흑백

    func grayscaleBinding(for kind: ShareTemplateKind) -> Binding<Bool> {
        Binding(
            get: { self.photoGrayscale[kind] ?? kind.photoIsGrayscale },
            set: { self.photoGrayscale[kind] = $0 }
        )
    }

    // MARK: - 되돌리기

    var hasEdits: Bool {
        !photos.isEmpty || !removedSlots.isEmpty || mainAdjustment != PhotoAdjustment()
            || !slotAdjustments.isEmpty || !photoGrayscale.isEmpty
    }

    func reset() {
        photos = [:]
        removedSlots = []
        mainAdjustment = PhotoAdjustment()
        slotAdjustments = [:]
        photoGrayscale = [:]
    }
}
