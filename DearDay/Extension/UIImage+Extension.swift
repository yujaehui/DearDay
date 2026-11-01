//
//  UIImage+Extension.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/5/26.
//

import UIKit
import SwiftUI
import PhotosUI

extension UIImage {
    /// 큰 사진을 메모리에 다 올리지 않고 긴 변이 `maxPixelSize` 이하가 되도록 줄여 읽는다.
    /// 기본값은 최신 아이폰 화면의 긴 변(약 2,600px) 정도.
    static func downsampled(from data: Data, maxPixelSize: CGFloat = 2600) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else { return nil }

        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ] as CFDictionary

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

extension PhotosPickerItem {
    /// 사진 보관함에서 고른 사진을 줄여서 불러온다. 실패하면 `nil`.
    func loadDownsampledImage() async -> UIImage? {
        do {
            guard let data = try await loadTransferable(type: Data.self) else { return nil }
            return UIImage.downsampled(from: data)
        } catch {
            print("사진 불러오기 실패: \(error)")
            return nil
        }
    }
}
