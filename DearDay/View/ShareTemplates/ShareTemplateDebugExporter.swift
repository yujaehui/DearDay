//
//  ShareTemplateDebugExporter.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

#if DEBUG
/// 개발용 도우미: 모든 공유 템플릿(사진 있음 + 없음)을 앱 Documents 폴더에 PNG로 렌더링한다.
/// 실제 공유 시트를 UI 자동화로 조작하지 않고도 시뮬레이터에서 꺼내 픽셀 단위로 확인할 수 있다.
/// `--export-share-templates` 인자로 실행했을 때만 동작한다.
@MainActor
enum ShareTemplateDebugExporter {
    static func exportAllIfRequested() {
        guard ProcessInfo.processInfo.arguments.contains("--export-share-templates") else { return }
        let photoData = ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
        let noPhotoData = ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: nil)

        for kind in ShareTemplateKind.allCases {
            export(kind: kind, data: photoData, suffix: "photo")
            export(kind: kind, data: noPhotoData, suffix: "nophoto")
        }
    }

    private static func export(kind: ShareTemplateKind, data: ShareTemplateData, suffix: String) {
        guard let image = kind.renderImage(data: data), let pngData = image.pngData() else { return }

        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let filename = String(format: "template%02d_%@.png", kind.rawValue, suffix)
        let url = documents.appendingPathComponent(filename)
        try? pngData.write(to: url)
    }
}
#endif
