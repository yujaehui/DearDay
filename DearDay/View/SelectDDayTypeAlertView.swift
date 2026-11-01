//
//  SelectDDayTypeAlertView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/30/24.
//

import SwiftUI

/// 디데이 계산 방법 선택 팝업. 나타날 때 배경이 서서히 어두워지고 카드가 살짝 커지며 떠오르고,
/// 닫힐 때는 반대로 사라진 뒤에 바인딩을 내린다.
struct SelectDDayTypeAlertView: View {
    @Binding var isPresentedSelectDDayTypeAlertView: Bool
    @Binding var selectedDDayType: DDayType
    @Binding var navigateToAddDDayView: Bool

    /// 등장/퇴장 애니메이션 상태
    @State private var isShown = false
    /// 닫히는 중인지 — 퇴장할 때는 아래로 떨어지지 않고 제자리에서 살짝 작아지며 사라진다.
    @State private var isClosing = false

    private let showAnimation = Animation.spring(response: 0.38, dampingFraction: 0.82)
    private let hideDuration: Double = 0.28
    private var hideAnimation: Animation { .easeOut(duration: hideDuration) }
    
    var body: some View {
        ZStack {
            Color.ds(.dim).opacity(isShown ? 0.8 : 0)
                .edgesIgnoringSafeArea(.all)
                // 바깥을 탭해도 닫힌다.
                .onTapGesture { close() }
            
            VStack {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("계산 방법을 선택하세요")
                            .dsForeground(.textSecondary)
                        Spacer()
                        Button {
                            close()
                        } label: {
                            Image(systemName: "xmark")
                                .dsForeground(.textSecondary)
                                .dsFont(.title3)
                        }
                    }
                    .padding(.bottom)
                    
                    Button {
                        selectedDDayType = .dDay
                        close { navigateToAddDDayView = true }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("D-Day")
                                .dsForeground(.textPrimary)
                                .dsFont(.title3Bold)
                            Text("시험, 생일 등 (D+는 0부터 시작)")
                                .dsForeground(.textSecondary)
                        }
                    }
                    
                    Divider()
                    
                    Button {
                        selectedDDayType = .numberOfDays
                        close { navigateToAddDDayView = true }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("날짜 수")
                                .dsForeground(.textPrimary)
                                .dsFont(.title3Bold)
                            Text("연인 기념일 등 (D+는 1부터 시작)")
                                .dsForeground(.textSecondary)
                        }
                    }
                }
                .padding(.vertical)
                .padding(.horizontal)
                .dsBackground(.surface)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: Color.ds(.shadow).opacity(isShown ? 0.25 : 0), radius: 16, x: 0, y: 6)
                .padding()
                .scaleEffect(isShown ? 1 : (isClosing ? 0.96 : 0.92))
                .offset(y: isShown || isClosing ? 0 : 24)
                .opacity(isShown ? 1 : 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.clear)
        }
        .onAppear {
            withAnimation(showAnimation) { isShown = true }
        }
    }

    /// 퇴장 애니메이션이 끝난 뒤 팝업을 내리고, 필요하면 다음 동작(추가 화면 이동)을 이어서 한다.
    private func close(then completion: (() -> Void)? = nil) {
        guard !isClosing else { return }
        isClosing = true
        // 퇴장 애니메이션이 완전히 끝난 뒤에 뷰를 내려야 중간에 뚝 끊기지 않는다.
        let finish = {
            isPresentedSelectDDayTypeAlertView = false
            completion?()
        }
        if #available(iOS 17, *) {
            withAnimation(hideAnimation) { isShown = false } completion: { finish() }
        } else {
            withAnimation(hideAnimation) { isShown = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + hideDuration) { finish() }
        }
    }
}
