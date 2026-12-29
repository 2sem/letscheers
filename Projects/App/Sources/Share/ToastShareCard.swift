//
//  ToastShareCard.swift
//  letscheers
//

import SwiftUI
import LinkPresentation
import UniformTypeIdentifiers

/// PNG payload for `ShareLink`. Exported as a bare image: Kakao and Messages drop
/// the image when a URL rides along in the same item, so the App Store link goes
/// in the share *message* instead.
struct ToastShareCard: Transferable {
    let pngData: Data
    let preview: Image

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { card in
            card.pngData
        }
    }
}

// MARK: - Renderer

enum ToastShareRenderer {
    /// 1080x1350 px (360x450 pt at 3x). Must run on the main actor.
    @MainActor
    static func renderUIImage(for toast: Toast) -> UIImage? {
        let renderer = ImageRenderer(content: ShareCardView(toast: toast))
        renderer.scale = 3
        return renderer.uiImage
    }

    @MainActor
    static func renderCard(for toast: Toast) -> ToastShareCard? {
        guard let image = renderUIImage(for: toast),
              let data = image.pngData() else { return nil }
        return ToastShareCard(pngData: data, preview: Image(uiImage: image))
    }
}

// MARK: - Share Button

/// A button that presents the system share sheet with the rendered card image
/// (falling back to plain text if rendering fails) and logs share analytics
/// consistently across touch and VoiceOver activations.
struct ToastShareButton<Label: View>: View {
    let toast: Toast
    var source: AppAnalytics.ActionSource = .detail
    @ViewBuilder let label: () -> Label

    @State private var renderedImage: UIImage?

    var body: some View {
        Button {
            ToastSharePresenter.present(toast, cardImage: renderedImage, source: source)
        } label: {
            label()
        }
        .task(id: toast.no) {
            renderedImage = ToastShareRenderer.renderUIImage(for: toast)
        }
    }
}

// MARK: - Direct presenter

/// Opens the system share sheet for card or plain-text sharing and records the
/// corresponding analytics event.
enum ToastSharePresenter {
    @MainActor
    static func present(_ toast: Toast, cardImage: UIImage? = nil, source: AppAnalytics.ActionSource = .categoryList) {
        let items: [Any]
        let format: AppAnalytics.ShareFormat
        if let image = cardImage ?? ToastShareRenderer.renderUIImage(for: toast) {
            items = [
                ToastShareImageItem(image: image, title: toast.title),
                ToastShareMessageItem(message: "술마셔 건배사 \(AppLinks.appStore.absoluteString)"),
            ]
            format = .card
        } else {
            items = [toast.shareText]
            format = .text
        }
        AppAnalytics.logToastShare(format: format, source: source, toast: toast)
        presentActivitySheet(items: items)
    }

    @MainActor
    static func presentText(_ toast: Toast, source: AppAnalytics.ActionSource) {
        AppAnalytics.logToastShare(format: .text, source: source, toast: toast)
        presentActivitySheet(items: [toast.shareText])
    }

    @MainActor
    private static func presentActivitySheet(items: [Any]) {
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else { return }

        var presenter = rootVC
        while let presented = presenter.presentedViewController { presenter = presented }
        activityVC.popoverPresentationController?.sourceView = presenter.view
        presenter.present(activityVC, animated: true)
    }
}

/// Provides a bare `UIImage` payload (so KakaoTalk and Messages keep the image)
/// alongside `LPLinkMetadata` for the share sheet preview header.
private final class ToastShareImageItem: NSObject, UIActivityItemSource {
    let image: UIImage
    let title: String

    init(image: UIImage, title: String) {
        self.image = image
        self.title = title
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        image
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? {
        image
    }

    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = title
        metadata.iconProvider = NSItemProvider(object: image)
        return metadata
    }
}

/// Companion App Store message for destinations that support text alongside an
/// image (e.g. Mail), while returning `nil` for KakaoTalk, Messages, and
/// image-only destinations so they keep the standalone card image.
private final class ToastShareMessageItem: NSObject, UIActivityItemSource {
    let message: String

    init(message: String) {
        self.message = message
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        ""
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? {
        guard let activityType else { return nil }
        let imageOnlyTypes: Set<UIActivity.ActivityType> = [
            .message,
            .saveToCameraRoll,
            .copyToPasteboard,
            .airDrop,
            .assignToContact,
            .print,
        ]
        if imageOnlyTypes.contains(activityType) || activityType.rawValue.localizedCaseInsensitiveContains("kakao") {
            return nil
        }
        return message
    }
}
