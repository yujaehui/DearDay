//
//  Template13NowPlayingView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/3/26.
//

import SwiftUI

/// 13 — 뮤직 플레이어. 제어 센터의 "지금 재생 중" 카드: 반투명 유리 카드 위의 정사각형 앨범 아트,
/// 곡 정보로 쓴 디데이(제목 / "since {시작일}" 또는 "on {디데이}"), 진행 바, 재생 버튼, 볼륨 바,
/// AirPlay 모양의 "Dear Day" 버튼. 어두운 바탕은 스토리 배경이다 (`ShareTemplateKind.storyBackground`).
struct Template13NowPlayingView: View {
    let data: ShareTemplateData

    /// 앨범 커버 같은 정사각형 아트워크
    static let artworkSize = CGSize(width: 624, height: 624)

    private let cardWidth: CGFloat = 740
    private let cardPadding: CGFloat = 58
    private let cornerRadius: CGFloat = 76
    private let secondary = Color.ds(.template(.white)).opacity(0.6)

    var body: some View {
        VStack(spacing: 0) {
            artwork

            trackRow
                .padding(.top, 52)

            progress
                .padding(.top, 52)

            controls
                .padding(.top, 64)

            volume
                .padding(.top, 72)

            airPlayPill
                .padding(.top, 52)
        }
        .padding(.top, cardPadding)
        .padding(.bottom, 52)
        .padding(.horizontal, cardPadding)
        .frame(width: cardWidth)
        .background(glass)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.ds(.template(.white)).opacity(0.28), lineWidth: 2)
        )
    }

    // MARK: - 카드

    /// 반투명 유리: 흐리게 만든 사진 위에 밝은 회색을 덮는다 (사진이 없으면 회색만)
    @ViewBuilder
    private var glass: some View {
        ZStack {
            if let image = data.photo {
                let backdrop = data.isPhotoGrayscale(for: .nowPlaying) ? image.grayscaled() : image
                Image(uiImage: backdrop.blurredBackdrop())
                    .resizable()
                    .scaledToFill()
            }
            Color.ds(.template(.nowPlayingGlass)).opacity(data.hasPhoto ? 0.62 : 1)
        }
    }

    private var artwork: some View {
        Group {
            if let image = data.photo {
                AdjustedSlotPhoto(
                    image: image,
                    slotSize: Self.artworkSize,
                    adjustment: data.photoAdjustment(forSlot: 0),
                    grayscale: data.isPhotoGrayscale(for: .nowPlaying)
                )
            } else {
                ZStack {
                    LinearGradient(colors: [Color.ds(.template(.nowPlayingArtworkTop)), Color.ds(.template(.nowPlayingArtworkBottom))], startPoint: .top, endPoint: .bottom)
                    Text(data.dDayText)
                        .dsFont(.pretendard(150, .semibold))
                        .dsForeground(.template(.white))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .padding(.horizontal, 40)
                }
                .frame(width: Self.artworkSize.width, height: Self.artworkSize.height)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.ds(.template(.black)).opacity(0.25), radius: 24, x: 0, y: 12)
        .shareSlotTappable(0)
    }

    // MARK: - 곡 정보

    private var trackRow: some View {
        HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text(data.title)
                    .dsFont(.pretendard(32, .semibold))
                    .dsForeground(.template(.white))
                Text("\(data.dateWord) \(data.dateText)")
                    .dsFont(.pretendard(30))
                    .foregroundStyle(secondary)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            Text("•••")
                .dsFont(.pretendard(26, .bold))
                .foregroundStyle(Color.ds(.template(.white)).opacity(0.75))
        }
    }

    /// 재생 진행 바 — 왼쪽은 디데이, 오른쪽 남은 시간은 실제 값 대신 "--:--"로 둔다.
    /// (진행 정도는 장식용으로 고정)
    private var progress: some View {
        VStack(spacing: 14) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.ds(.template(.white)).opacity(0.32))
                    Capsule()
                        .fill(Color.ds(.template(.white)).opacity(0.92))
                        .frame(width: geometry.size.width * 0.38)
                }
            }
            .frame(height: 14)

            HStack {
                Text(data.dDayTextWithPrefix)
                Spacer()
                Text("--:--")
            }
            .dsFont(.pretendard(26, .medium))
            .monospacedDigit()
            .foregroundStyle(secondary)
        }
    }

    private var controls: some View {
        HStack(spacing: 96) {
            Image(systemName: "backward.fill")
                .dsFont(.pretendard(60))
            Image(systemName: "play.fill")
                .dsFont(.pretendard(84))
            Image(systemName: "forward.fill")
                .dsFont(.pretendard(60))
        }
        .dsForeground(.template(.white))
    }

    private var volume: some View {
        HStack(spacing: 26) {
            Image(systemName: "speaker.fill")
                .dsFont(.pretendard(26))
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.ds(.template(.white)).opacity(0.32))
                    Capsule()
                        .fill(Color.ds(.template(.white)).opacity(0.92))
                        .frame(width: geometry.size.width * 0.2)
                }
            }
            .frame(height: 14)
            Image(systemName: "speaker.wave.3.fill")
                .dsFont(.pretendard(26))
        }
        .foregroundStyle(secondary)
    }

    private var airPlayPill: some View {
        HStack(spacing: 12) {
            Image(systemName: "airplayaudio")
            Text("Dear Day")
        }
        .dsFont(.pretendard(30))
        .dsForeground(.template(.white))
        .padding(.vertical, 18)
        .padding(.horizontal, 34)
        .background(Capsule().fill(Color.ds(.template(.white)).opacity(0.16)))
    }
}

#Preview {
    Template13NowPlayingView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .background(Color.ds(.template(.nowPlayingGround)))
    .scaleEffect(0.4)
}
