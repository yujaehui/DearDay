//
//  FontLicenseView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/5/26.
//

import SwiftUI

/// 앱에 번들한 폰트의 저작권과 라이선스. 메인 화면 메뉴의 "폰트 라이선스"에서 연다.
/// 국민대학교 성곡 세리프(CC BY-ND)는 저작권 표시가 라이선스 조건이다.
struct FontLicenseView: View {
    @Environment(\.dismiss) private var dismiss

    private struct FontLicense: Identifiable {
        let name: String
        let usage: String
        let copyright: String
        let license: String
        let url: String
        var id: String { name }
    }

    private static let ofl = "SIL Open Font License 1.1"
    private static let oflURL = "https://openfontlicense.org"

    private let fonts: [FontLicense] = [
        FontLicense(
            name: "Pretendard",
            usage: "앱 기본 서체",
            copyright: "Copyright © 2021 Kil Hyung-jin",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "Courier Prime",
            usage: "공유 템플릿",
            copyright: "Copyright 2015 The Courier Prime Project Authors",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "나눔고딕코딩",
            usage: "공유 템플릿",
            copyright: "Copyright © 2009 NAVER Corp. Font designed by Sandoll Communications Inc.",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "Archivo",
            usage: "공유 템플릿",
            copyright: "Copyright 2020 The Archivo Project Authors",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "Diphylleia",
            usage: "공유 템플릿",
            copyright: "Copyright 2022 The Diphylleia Project Authors",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "Great Vibes",
            usage: "공유 템플릿",
            copyright: "Copyright 2010 The Great Vibes Pro Project Authors",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "Mr Dafoe",
            usage: "공유 템플릿",
            copyright: "Copyright © 2004 Alejandro Paul, with Reserved Font Name \"Mr Dafoe\"",
            license: ofl, url: oflURL
        ),
        FontLicense(
            name: "그리운 오미리",
            usage: "공유 템플릿",
            copyright: "Copyright © TypeE Corp. & Hyo kyung Oh",
            license: "그리운 폰트 라이선스",
            url: "https://www.griun.co.kr/license"
        ),
        FontLicense(
            name: "국민대학교 성곡 세리프",
            usage: "공유 템플릿",
            copyright: "© 국민대학교 (Kookmin University)",
            license: "CC BY-ND 4.0",
            url: "https://creativecommons.org/licenses/by-nd/4.0/deed.ko"
        )
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(fonts) { font in
                        row(font)
                    }
                } footer: {
                    Text("각 폰트의 저작권은 원저작자에게 있으며, 폰트 파일은 수정하지 않고 사용합니다.")
                        .dsFont(.caption)
                        .dsForeground(.textTertiary)
                }
                .listRowBackground(Color.ds(.surface))
            }
            .scrollContentBackground(.hidden)
            .dsBackground(.groupedBackground)
            .navigationTitle("폰트 라이선스")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("닫기") { dismiss() }
                        .dsForeground(.textSecondary)
                }
            }
        }
    }

    private func row(_ font: FontLicense) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(font.name)
                    .dsFont(.headline)
                    .dsForeground(.textPrimary)
                Spacer()
                Text(font.usage)
                    .dsFont(.caption)
                    .dsForeground(.textTertiary)
            }
            Text(font.copyright)
                .dsFont(.footnote)
                .dsForeground(.textSecondary)
            if let url = URL(string: font.url) {
                Link(font.license, destination: url)
                    .dsFont(.footnote)
                    .dsForeground(.textSecondary)
                    .underline()
            }
        }
        .padding(.vertical, 4)
    }
}
