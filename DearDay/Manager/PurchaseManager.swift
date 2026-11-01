//
//  PurchaseManager.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/1/26.
//

import StoreKit

/// 인앱 결제(StoreKit 2). 00 Basic을 뺀 공유 템플릿은 "프리미엄 템플릿"을 한 번 구매하면 계속 쓸 수 있다.
@MainActor
final class PurchaseManager: ObservableObject {
    static let shared = PurchaseManager()

    /// 앱스토어 커넥트에 등록한 비소모성 상품 ID
    static let premiumTemplatesID = "com.j.DearDay.premiumTemplates"

    @Published private(set) var product: Product?
    @Published private(set) var isPremiumUnlocked: Bool

    enum PurchaseOutcome {
        case purchased
        /// 사용자가 결제 창을 닫음
        case cancelled
        /// 보호자 승인(구매 요청) 등으로 결제가 보류됨 — 승인되면 `Transaction.updates`로 들어온다.
        case pending
    }

    /// 마지막으로 확인한 구매 상태. 앱을 켜자마자 잠금 표시가 깜빡이지 않게 하는 용도이고,
    /// 실제 권한은 항상 `Transaction.currentEntitlements`로 다시 확인한다.
    private let cacheKey = "isPremiumTemplatesUnlocked"
    private var updatesTask: Task<Void, Never>?

    private init() {
        isPremiumUnlocked = UserDefaults.standard.bool(forKey: cacheKey)
        // 다른 기기에서 산 것, 보류됐다가 승인된 것, 환불된 것이 앱 실행 중에 들어온다.
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self?.refreshEntitlements()
            }
        }
        Task {
            await refreshEntitlements()
            await loadProduct()
        }
    }

    deinit {
        updatesTask?.cancel()
    }

    func loadProduct() async {
        guard product == nil else { return }
        do {
            product = try await Product.products(for: [Self.premiumTemplatesID]).first
        } catch {
            print("인앱 상품을 불러오지 못했습니다: \(error)")
        }
    }

    /// 지금 이 계정이 프리미엄 템플릿을 가지고 있는지 다시 확인한다 (환불되면 잠긴다).
    func refreshEntitlements() async {
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.premiumTemplatesID,
               transaction.revocationDate == nil {
                unlocked = true
            }
        }
        setUnlocked(unlocked)
    }

    func purchase() async throws -> PurchaseOutcome {
        if product == nil { await loadProduct() }
        guard let product else { throw PurchaseError.productUnavailable }

        switch try await product.purchase() {
        case .success(let verification):
            guard case .verified(let transaction) = verification else { throw PurchaseError.unverified }
            await transaction.finish()
            await refreshEntitlements()
            return .purchased
        case .userCancelled:
            return .cancelled
        case .pending:
            return .pending
        @unknown default:
            return .cancelled
        }
    }

    /// 구매 복원 — 앱을 지웠다 깔았거나 기기를 바꿨을 때. 앱스토어 로그인 창이 뜰 수 있다.
    func restore() async throws {
        try await AppStore.sync()
        await refreshEntitlements()
    }

    private func setUnlocked(_ unlocked: Bool) {
        isPremiumUnlocked = unlocked
        UserDefaults.standard.set(unlocked, forKey: cacheKey)
    }
}

enum PurchaseError: LocalizedError {
    case productUnavailable
    case unverified

    var errorDescription: String? {
        switch self {
        case .productUnavailable: return "상품 정보를 불러오지 못했어요. 네트워크 연결을 확인하고 다시 시도해 주세요."
        case .unverified: return "결제를 확인하지 못했어요. 잠시 후 구매 복원을 눌러 주세요."
        }
    }
}
