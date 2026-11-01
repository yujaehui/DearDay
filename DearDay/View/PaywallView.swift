//
//  PaywallView.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/1/26.
//

import SwiftUI

/// 프리미엄 템플릿 구매 화면. 공유 시트에서 잠긴 템플릿을 공유하려고 할 때 뜬다.
struct PaywallView: View {
    @ObservedObject private var purchases = PurchaseManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var isWorking = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isPresentedAlert = false

    private var premiumCount: Int {
        ShareTemplateKind.allCases.filter(\.isPremium).count
    }

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "lock.open")
                .dsFont(.largeTitle)
                .dsForeground(.textPrimary)
                .padding(.top, 36)

            Text("모든 템플릿 잠금 해제")
                .dsFont(.title3Bold)
                .dsForeground(.textPrimary)
                .padding(.top, 16)

            Text("한 번 결제하면 \(premiumCount)가지 스토리 템플릿을\n계속 사용할 수 있어요.")
                .dsFont(.subheadline)
                .dsForeground(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 8)

            Spacer(minLength: 24)

            Button {
                Task { await purchase() }
            } label: {
                HStack {
                    if isWorking {
                        ProgressView().tint(Color.ds(.onButtonPrimary))
                    } else {
                        Text(purchaseTitle)
                            .dsFont(.calloutBold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .dsForeground(.onButtonPrimary)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ds(.buttonPrimary)))
            }
            .disabled(isWorking)

            Button("구매 복원") {
                Task { await restore() }
            }
            .dsFont(.footnote)
            .dsForeground(.textSecondary)
            .disabled(isWorking)
            .padding(.top, 14)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(Color.ds(.groupedBackground).ignoresSafeArea())
        .task { await purchases.loadProduct() }
        .onChange(of: purchases.isPremiumUnlocked) { unlocked in
            if unlocked { dismiss() }
        }
        .alert(alertTitle, isPresented: $isPresentedAlert) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    private var purchaseTitle: String {
        guard let product = purchases.product else { return "잠금 해제" }
        return "\(product.displayPrice)에 잠금 해제"
    }

    private func purchase() async {
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await purchases.purchase() {
            case .purchased, .cancelled:
                break
            case .pending:
                showAlert("승인을 기다리고 있어요", "구매가 승인되면 템플릿이 자동으로 열려요.")
            }
        } catch {
            showAlert("결제하지 못했어요", error.localizedDescription)
        }
    }

    private func restore() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await purchases.restore()
            if !purchases.isPremiumUnlocked {
                showAlert("복원할 구매가 없어요", "이 Apple 계정으로 구매한 내역을 찾지 못했어요.")
            }
        } catch {
            showAlert("복원하지 못했어요", error.localizedDescription)
        }
    }

    private func showAlert(_ title: String, _ message: String) {
        alertTitle = title
        alertMessage = message
        isPresentedAlert = true
    }
}

#Preview {
    PaywallView()
}
