// MARK: - MessageViewController.swift

import UIKit

final class MessageViewController: UIViewController {

    // MARK: Views
    private let tableView = UITableView()
    private let bottomBar = UIView()
    private let textField = UITextField()
    private let probeView = KeyboardProbeView()

    // MARK: Constraints
    private var bottomBarKeyboardConstraint: NSLayoutConstraint!
    private var bottomBarFixedConstraint: NSLayoutConstraint!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        setupKeyboard()
    }

    // MARK: - Setup

    private func setupViews() {
        view.addSubview(tableView)
        view.addSubview(bottomBar)
        bottomBar.backgroundColor = .systemBackground
        bottomBar.addSubview(textField)

        textField.borderStyle = .roundedRect
        textField.placeholder = "输入消息"
        textField.translatesAutoresizingMaskIntoConstraints = false
    }

    private func setupConstraints() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.translatesAutoresizingMaskIntoConstraints = false

        bottomBarKeyboardConstraint = bottomBar.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        bottomBarFixedConstraint   = bottomBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),

            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.heightAnchor.constraint(equalToConstant: 56),
            bottomBarFixedConstraint,

            textField.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor, constant: 12),
            textField.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -12),
            textField.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),
        ])
    }

    private func setupKeyboard() {
        tableView.keyboardDismissMode = .interactive
        textField.inputAccessoryView = probeView

        probeView.onFrameChange = { [weak self] in
            print("onFrameChange")
            self?.handleProbeFrameChange()
        }

        tableView.panGestureRecognizer.addTarget(self, action: #selector(handlePan(_:)))

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - Pan 手势

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        switch gesture.state {
        case .began, .changed:
            probeView.startTracking()
        case .ended, .cancelled, .failed:
            probeView.stopTracking()
        default:
            break
        }
    }

    // MARK: - Probe 回调

    private func handleProbeFrameChange() {
        guard let window = view.window else { return }
        let probeY = probeView.convert(CGPoint.zero, to: window).y
        let keyboardHeight = window.bounds.height - probeY

        guard keyboardHeight > 0 else { return }

        bottomBarFixedConstraint.isActive = false
        bottomBarKeyboardConstraint.constant = -keyboardHeight
        bottomBarKeyboardConstraint.isActive = true
        view.layoutIfNeeded()
    }

    // MARK: - 键盘通知

    @objc private func keyboardWillShow(_ notification: Notification) {
        probeView.startTracking()
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        let curveRaw = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? 0

        probeView.stopTracking()

        bottomBarKeyboardConstraint.isActive = false
        bottomBarFixedConstraint.isActive = true

        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: UIView.AnimationOptions(rawValue: curveRaw << 16)
        ) {
            self.view.layoutIfNeeded()
        }
    }
}
