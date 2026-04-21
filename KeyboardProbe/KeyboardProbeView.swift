// MARK: - KeyboardProbeView.swift

import UIKit

final class KeyboardProbeView: UIInputView {

    var onFrameChange: (() -> Void)?
    private var displayLink: CADisplayLink?
    private var lastWindowY: CGFloat = .nan

    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: 0),
                   inputViewStyle: .default)
        backgroundColor = .clear
        translatesAutoresizingMaskIntoConstraints = false
    }

    required init?(coder: NSCoder) { fatalError() }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: 0)
    }

    func startTracking() {
        guard displayLink == nil else { return }
        displayLink = CADisplayLink(target: self, selector: #selector(tick))
        displayLink?.add(to: .main, forMode: .common)
    }

    func stopTracking() {
        displayLink?.invalidate()
        displayLink = nil
        lastWindowY = .nan
    }

    @objc private func tick() {
        guard let window = self.window,
              let appWindow = UIApplication.shared.connectedScenes
                  .compactMap({ $0 as? UIWindowScene })
                  .flatMap({ $0.windows })
                  .first(where: { $0.isKeyWindow })
        else { return }

        let currentY = self.convert(CGPoint.zero, to: appWindow).y
        guard currentY != lastWindowY else { return }
        lastWindowY = currentY
        onFrameChange?()
    }
}
