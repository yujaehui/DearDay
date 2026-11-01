//
//  Template11HeartView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 하트 모양 마스크. 디자인 스펙의 경로(760x990 박스 기준)를 그대로 가져와, 윤곽이 `rect`의 네 변에
/// 닿도록 늘린다.
private struct HeartShape: Shape {
    /// 760x990 박스 안에서 스펙 경로가 실제로 차지하는 범위 — 곡선이 박스 가장자리까지 닿지 않는다.
    static let specBounds = CGRect(x: 72.795, y: 86.25, width: 614.41, height: 903.75)

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 380, y: 990))
        path.addCurve(to: CGPoint(x: 190, y: 110), control1: CGPoint(x: 35, y: 714), control2: CGPoint(x: -6, y: 230))
        path.addCurve(to: CGPoint(x: 380, y: 202), control1: CGPoint(x: 302, y: 41), control2: CGPoint(x: 360, y: 138))
        path.addCurve(to: CGPoint(x: 570, y: 110), control1: CGPoint(x: 400, y: 138), control2: CGPoint(x: 458, y: 41))
        path.addCurve(to: CGPoint(x: 380, y: 990), control1: CGPoint(x: 766, y: 230), control2: CGPoint(x: 725, y: 714))
        path.closeSubpath()

        let bounds = Self.specBounds
        let transform = CGAffineTransform(translationX: rect.minX, y: rect.minY)
            .scaledBy(x: rect.width / bounds.width, y: rect.height / bounds.height)
            .translatedBy(x: -bounds.minX, y: -bounds.minY)
        return path.applying(transform)
    }
}

/// 11 — 하트 포스터. 가장 까다로운 레이아웃: 하트 모양으로 자른 사진과, 하트 윤곽에 걸치도록 흩어진
/// 점 글자 묶음 두 개(COMET / D+116) — 동그랗게 고르게 배치하지 않는다. 좌표는 5글자 기준 스펙 그대로이고,
/// 더 길거나 짧은 글자는 공식을 새로 만들지 않고 같은 배치를 재사용하거나 이어 붙인다.
///
/// 패널은 3:4, 하트는 1:1이다 (스펙의 좁은 하트를 옆으로 늘려 전형적인 ♥ 모양으로). 하트는 패널 가운데에
/// 패널 색 여백을 두고 놓이고, 스펙의 점 좌표도 같은 배율로 옮겨 윤곽의 같은 자리에 오게 한다.
struct Template11HeartView: View {
    let data: ShareTemplateData

    /// 패널 (3:4)
    static let panelSize = CGSize(width: 810, height: 1080)
    /// 하트 박스 (1:1), 패널 양옆에 30px씩 여백
    /// 점으로 찍는 제목의 최대 글자 수
    static let maxTitleLength = 30

    static let heartSize = CGSize(width: 750, height: 750)

    /// 버건디 + 크림 (스펙의 핑크 + 블랙을 대체)
    private let panelColor = Color.ds(.template(.heartPanel))
    private let dotColor = Color.ds(.template(.heartDot))
    private var heartSize: CGSize { Self.heartSize }
    private var panelSize: CGSize { Self.panelSize }
    /// 하트를 패널 가운데에 둔다.
    private var heartOrigin: CGPoint {
        CGPoint(x: (panelSize.width - heartSize.width) / 2, y: (panelSize.height - heartSize.height) / 2)
    }
    /// 하트 크기에 맞춰 줄인 점 크기 (예전 810 폭 하트에서 74px) — 점끼리 겹치지 않게 한다.
    private var dotSize: CGFloat { 74 * heartSize.width / 810 }
    /// 점이 패널 가장자리에서 최소한 이만큼 안쪽에 있게 한다.
    private let dotInset: CGFloat = 16

    /// 스펙은 760x990 하트 박스를 840x1080 패널의 (40, 50)에 두었다. 아래 점 좌표는 그 원래 패널 기준이다.
    private let specHeartOrigin = CGPoint(x: 40, y: 50)

    private let titleClusterPoints: [CGPoint] = [
        CGPoint(x: 30, y: 236), CGPoint(x: 108, y: 186), CGPoint(x: 184, y: 252),
        CGPoint(x: 158, y: 338), CGPoint(x: 230, y: 404),
    ]
    private let dDayClusterPoints: [CGPoint] = [
        CGPoint(x: 524, y: 566), CGPoint(x: 596, y: 630), CGPoint(x: 668, y: 694),
        CGPoint(x: 700, y: 782), CGPoint(x: 632, y: 850),
    ]

    var body: some View {
        VStack(spacing: 0) {
            heartPanel

            bottomRow
                .padding(.top, 44)
        }
    }

    private var heartPanel: some View {
        ZStack(alignment: .topLeading) {
            panelColor
            heartArea
                .absolutePosition(x: heartOrigin.x, y: heartOrigin.y)
            // 점이 패널(3:4)을 넘지 않도록 제목은 30자까지만 쓴다.
            dotCluster(text: String(data.title.prefix(Self.maxTitleLength)), basePoints: titleClusterPoints, columnFallback: true)
            dotCluster(text: data.dDayTextWithPrefix, basePoints: dDayClusterPoints, columnFallback: false)
        }
        .frame(width: panelSize.width, height: panelSize.height)
    }

    private var heartArea: some View {
        Group {
            if let image = data.photo {
                AdjustedSlotPhoto(image: image, slotSize: heartSize, adjustment: data.photoAdjustment(forSlot: 0), grayscale: data.isPhotoGrayscale(for: .heart))
                    .clipShape(HeartShape())
            } else {
                HeartShape()
                    .fill(Color.ds(.template(.heartPlaceholder)))
                    .frame(width: heartSize.width, height: heartSize.height)
            }
        }
        .shareSlotTappable(0)
    }

    private var bottomRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(data.isCountingUp ? "Start Date:" : "D-Day:")

            Spacer()

            HStack(spacing: 0) {
                Text("\(data.dateText) · ")
                // 하트 안에 이미 디데이가 있으니 여기서는 감성 문구로
                Text("with love")
                    .foregroundStyle(dotColor)
                    .padding(.horizontal, 4)
                    .background(panelColor)
            }
        }
        .dsFont(.pretendard(26))
        .foregroundStyle(Color.ds(.template(.inkDeep)))
        .frame(width: panelSize.width)
    }

    // MARK: - 점 글자 묶음

    private func dotCluster(text: String, basePoints: [CGPoint], columnFallback: Bool) -> some View {
        // 공백마다 빈 점이 생기므로(예: "우리 처음 만난 날") 공백은 뺀다.
        let characters = Array(text.uppercased().filter { !$0.isWhitespace })
        let points = fittedInsidePanel(
            resolvedPoints(count: characters.count, basePoints: basePoints.map(mappedFromSpec), columnFallback: columnFallback)
        )
        return ForEach(characters.indices, id: \.self) { index in
            if index < points.count {
                dot(characters[index], at: points[index])
            }
        }
    }

    /// 점의 스펙 위치(왼쪽 위, 원래 패널 기준)를 하트를 늘린 배율대로 옮겨 하트 윤곽의 같은 자리에 둔다.
    private func mappedFromSpec(_ point: CGPoint) -> CGPoint {
        let bounds = HeartShape.specBounds
        let scaleX = heartSize.width / bounds.width
        let scaleY = heartSize.height / bounds.height
        let center = CGPoint(x: point.x + dotSize / 2 - specHeartOrigin.x, y: point.y + dotSize / 2 - specHeartOrigin.y)
        return CGPoint(
            x: heartOrigin.x + (center.x - bounds.minX) * scaleX - dotSize / 2,
            y: heartOrigin.y + (center.y - bounds.minY) * scaleY - dotSize / 2
        )
    }

    /// 하트가 패널 가장자리까지 닿으니 윤곽에 걸친 묶음이 패널 밖으로 나갈 수 있다 — 묶음 전체를 모양 그대로
    /// 안쪽으로 옮긴다.
    private func fittedInsidePanel(_ points: [CGPoint]) -> [CGPoint] {
        guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
              let minY = points.map(\.y).min(), let maxY = points.map(\.y).max() else { return points }
        let limit = CGPoint(x: panelSize.width - dotSize - dotInset, y: panelSize.height - dotSize - dotInset)
        let dx = minX < dotInset ? dotInset - minX : (maxX > limit.x ? limit.x - maxX : 0)
        let dy = minY < dotInset ? dotInset - minY : (maxY > limit.y ? limit.y - maxY : 0)
        return points.map { CGPoint(x: $0.x + dx, y: $0.y + dy) }
    }

    private func dot(_ character: Character, at point: CGPoint) -> some View {
        let size = dotSize
        return ZStack {
            Circle().fill(dotColor)
            // 사진이 없는 크림색 하트 위에서도 크림색 점이 보이게 테두리를 준다.
            Circle().strokeBorder(panelColor, lineWidth: 3)
            Text(String(character))
                .dsFont(.pretendard(dotSize * 0.4, .medium))
                .foregroundStyle(panelColor)
        }
        .frame(width: size, height: size)
        .absolutePosition(x: point.x, y: point.y)
    }

    /// 글자가 5자 이하면 스펙에서 손으로 배치한 자리를 재사용한다 (앞에서부터 잘라 써서 3글자 제목도 같은
    /// 자리 중 3곳에 놓인다). 더 긴 글자는 두 줄로 접거나(제목) 기존 방향으로 이어 붙인다(디데이 숫자)
    /// — 핸드오프 문서의 "타이틀이 5자를 넘으면 2열로 접습니다" 규칙.
    private func resolvedPoints(count: Int, basePoints: [CGPoint], columnFallback: Bool) -> [CGPoint] {
        if count <= basePoints.count {
            return Array(basePoints.prefix(count))
        }
        if columnFallback {
            let originX = basePoints.map(\.x).min() ?? 30
            let originY = basePoints.map(\.y).min() ?? 186
            let columnGap = dotSize + 14
            let rowGap = dotSize + 6
            // 패널 높이 안에 들어가는 만큼만 한 열에 쌓고, 넘치면 열을 늘린다.
            let maxPerColumn = max(Int((panelSize.height - originY - dotInset) / rowGap), 1)
            let perColumn = min(Int((Double(count) / 2.0).rounded(.up)), maxPerColumn)
            return (0..<count).map { index in
                let column = index / perColumn
                let row = index % perColumn
                return CGPoint(x: originX + CGFloat(column) * columnGap, y: originY + CGFloat(row) * rowGap)
            }
        } else {
            var points = basePoints
            while points.count < count {
                let last = points[points.count - 1]
                let prev = points[points.count - 2]
                points.append(CGPoint(x: last.x + (last.x - prev.x), y: last.y + (last.y - prev.y)))
            }
            return Array(points.prefix(count))
        }
    }
}

#Preview {
    Template11HeartView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}
