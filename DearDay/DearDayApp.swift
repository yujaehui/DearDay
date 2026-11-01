//
//  DearDayApp.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/14/24.
//

import SwiftUI

@main
struct DearDayApp: App {
    init() {
        RealmConfiguration.shared.configureRealm()
        DSAppearance.apply()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                // 따로 지정하지 않은 텍스트도 디자인 시스템 폰트·컬러를 쓰도록 기본값 설정
                .dsFont(.body)
                .dsForeground(.textPrimary)
                // 결제 상태 확인과 결제 업데이트 수신을 앱 시작 때 바로 시작한다.
                .task { await PurchaseManager.shared.refreshEntitlements() }
        }
    }
}
