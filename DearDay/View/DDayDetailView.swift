//
//  DDayDetailView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/14/24.
//

import SwiftUI
import RealmSwift

struct DDayDetailView: View {
    var dDayItem: DDayItem
    @ObservedObject var viewModel: DDayViewModel
    
    @State private var isPresentedAnniversaryView: Bool = false
    @State private var isPresentedEditDDayView: Bool = false
    @State private var isPresentedShareTemplateSheet: Bool = false
    @State private var isPresentedDeleteAlert = false
    @State private var isPresentedErrorAlert = false
    @State private var alertTitle = "오류"
    @State private var alertMessage = ""
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            DDayImageCardView(
                dDayItem: dDayItem,
                dDayText: viewModel.dDayText[dDayItem.pk] ?? "Loading...",
                dDayImage: viewModel.dDayImage[dDayItem.pk] ?? nil
            )
            .toolbar {
                ToolbarContent()
            }
            .sheet(isPresented: $isPresentedAnniversaryView) {
                AnniversaryView(dDayItem: dDayItem)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $isPresentedEditDDayView) {
                EditDDayView(dDayItem: dDayItem, viewModel: viewModel)
            }
            .sheet(isPresented: $isPresentedShareTemplateSheet) {
                ShareTemplateSheetView(
                    dDayItem: dDayItem,
                    dDayText: viewModel.dDayText[dDayItem.pk] ?? "Loading...",
                    dDayImage: viewModel.dDayImage[dDayItem.pk] ?? nil,
                    onShare: { image, backgroundColor in
                        shareToInstagramStory(
                            image: image,
                            backgroundTopColor: backgroundColor,
                            backgroundBottomColor: backgroundColor
                        )
                    }
                )
            }
            .alert("해당 디데이를 삭제하시겠습니까?", isPresented: $isPresentedDeleteAlert) {
                Button("취소", role: .cancel) { }
                Button("삭제", role: .destructive) {
                    viewModel.deleteDDay(dDayItem: dDayItem)
                    dismiss()
                }
            }
            .alert(isPresented: $isPresentedErrorAlert) {
                Alert(title: Text(alertTitle), message: Text(alertMessage), dismissButton: .default(Text("확인")))
            }
        }
    }
}

private extension DDayDetailView {
    @ToolbarContentBuilder
    func ToolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            DDayDetailMenu()
        }
        ToolbarItem(placement: .bottomBar) {
            if dDayItem.type == .numberOfDays {
                Button {
                    isPresentedAnniversaryView.toggle()
                } label: {
                    Text("기념일 보기")
                        // 앱 전체 기본 글꼴(Pretendard) 대신 1.2.x와 같은 시스템 글꼴
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    /// 지금 공유할 수 없으면 그 이유 (공유할 수 있으면 `nil`)
    var shareUnavailableReason: String? {
        guard let text = viewModel.dDayText[dDayItem.pk], text != "Loading..." else {
            return "디데이를 아직 계산하고 있어요.\n잠시 후 다시 시도해 주세요."
        }
        if let error = APIServiceError.allCases.first(where: { $0.shortErrorMessage == text }) {
            switch error {
            case .unknownError:
                // 날짜 자체가 변환 불가능해 다시 시도해도 같은 결과다.
                return "해당 날짜는 음력을 양력으로 바꿀 수 없어 디데이를 계산하지 못했어요.\n날짜를 확인해 주세요."
            case .networkUnavailable:
                return "네트워크 연결이 없어 음력 디데이를 계산하지 못했어요.\n연결 후 잠시 후 다시 시도해 주세요."
            default:
                return "음력 날짜를 양력으로 바꾸는 중 문제가 생겨 디데이를 계산하지 못했어요.\n(\(error.shortErrorMessage))\n잠시 후 다시 시도해 주세요."
            }
        }
        if text == "N/A" {
            return "디데이를 계산하지 못했어요.\n잠시 후 다시 시도해 주세요."
        }
        return nil
    }

    func DDayDetailMenu() -> some View {
        Menu {
            Section {
                Button {
                    $isPresentedEditDDayView.wrappedValue.toggle()
                } label: {
                    Label("수정", systemImage: "square.and.pencil")
                }
                Button(role: .destructive) {
                    $isPresentedDeleteAlert.wrappedValue.toggle()
                } label: {
                    Label("삭제", systemImage: "trash")
                }
            }
            Section {
                Button {
                    // 디데이가 아직 계산 중이거나 계산에 실패했으면 공유 이미지에 "Loading…"·오류 문구가
                    // 그대로 들어가므로, 이유를 알려 주고 공유 시트를 열지 않는다.
                    if let reason = shareUnavailableReason {
                        alertTitle = "지금은 공유할 수 없어요"
                        alertMessage = reason
                        isPresentedErrorAlert = true
                    } else {
                        isPresentedShareTemplateSheet.toggle()
                    }
                } label: {
                    Label("Instagram 공유", systemImage: "square.and.arrow.up")
                }
            }
        } label: {
            Image(systemName: "ellipsis")
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(90))
        }
    }
    
    func shareToInstagramStory(image: UIImage,
                               backgroundTopColor: String = "#FFFFFF",
                               backgroundBottomColor: String = "#FFFFFF") {
        
        guard let urlScheme = URL(string: "instagram-stories://share?source_application=\(InstagramAppID.id)") else {
            alertTitle = "오류"
            alertMessage = "Instagram URL Scheme이 잘못되었습니다.\n잠시 후 다시 시도해 주십시오."
            isPresentedErrorAlert = true
            return
        }

        guard UIApplication.shared.canOpenURL(urlScheme) else {
            alertTitle = "오류"
            alertMessage = "Instagram이 설치되어 있지 않습니다.\n설치 후 다시 시도해 주십시오."
            isPresentedErrorAlert = true
            return
        }

        guard let imageData = image.pngData() else {
            alertTitle = "오류"
            alertMessage = "이미지 데이터를 변환할 수 없습니다.\n잠시 후 다시 시도해 주십시오."
            isPresentedErrorAlert = true
            return
        }

        let pasteboardItems: [String: Any] = [
            "com.instagram.sharedSticker.stickerImage": imageData,
            "com.instagram.sharedSticker.backgroundTopColor": backgroundTopColor,
            "com.instagram.sharedSticker.backgroundBottomColor": backgroundBottomColor
        ]

        UIPasteboard.general.setItems([pasteboardItems], options: [:])
        UIApplication.shared.open(urlScheme, options: [:], completionHandler: nil)
    }
}

