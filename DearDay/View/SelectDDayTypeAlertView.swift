//
//  SelectDDayTypeAlertView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/30/24.
//

import SwiftUI

struct SelectDDayTypeAlertView: View {
    @Binding var isPresentedSelectDDayTypeAlertView: Bool
    @Binding var selectedDDayType: DDayType
    @Binding var navigateToAddDDayView: Bool
    
    var body: some View {
        ZStack {
            Color.ds(.dim).opacity(0.8)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("계산 방법을 선택하세요")
                            .dsForeground(.textSecondary)
                        Spacer()
                        Button {
                            isPresentedSelectDDayTypeAlertView.toggle()
                        } label: {
                            Image(systemName: "xmark")
                                .dsForeground(.textSecondary)
                                .dsFont(.title3)
                        }
                    }
                    .padding(.bottom)
                    
                    Button {
                        selectedDDayType = .dDay
                        isPresentedSelectDDayTypeAlertView.toggle()
                        navigateToAddDDayView = true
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
                        isPresentedSelectDDayTypeAlertView.toggle()
                        navigateToAddDDayView = true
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
                .padding()
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.clear)
        }
    }
}
