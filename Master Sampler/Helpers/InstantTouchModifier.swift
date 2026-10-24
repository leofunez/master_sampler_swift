//
//  InstantTouchModifier.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/10/26.
//
//  Installs a UIKit UILongPressGestureRecognizer (minimumPressDuration: 0)
//  directly on the hosting UIView. This fires at touchesBegan — the first
//  touch event iOS delivers, before SwiftUI's gesture disambiguation pipeline
//  runs. This is the same moment the repeat Timer fires, which is why repeat
//  feels instant while a DragGesture tap feels delayed.
//
//  Usage:
//    .instantTouch(onBegan: { ... }, onEnded: { ... })

import SwiftUI
import UIKit

// MARK: - Recognizer delegate + coordinator

private final class InstantTouchCoordinator: NSObject, UIGestureRecognizerDelegate {
	var onBegan: () -> Void
	var onEnded: () -> Void

	init(onBegan: @escaping () -> Void, onEnded: @escaping () -> Void) {
		self.onBegan = onBegan
		self.onEnded = onEnded
	}

	@objc func handleGesture(_ recognizer: UILongPressGestureRecognizer) {
		switch recognizer.state {
		case .began:
			onBegan()
		case .ended, .cancelled, .failed:
			onEnded()
		default:
			break
		}
	}

	// Allow this recognizer to fire simultaneously with SwiftUI's own
	// gesture recognizers (e.g. scroll, drag) so nothing is blocked.
	func gestureRecognizer(
		_ gestureRecognizer: UIGestureRecognizer,
		shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
	) -> Bool { true }

	// Never cancel touches in the view so SwiftUI visuals still update.
	func gestureRecognizer(
		_ gestureRecognizer: UIGestureRecognizer,
		shouldReceive touch: UITouch
	) -> Bool { true }
}

// MARK: - UIViewRepresentable overlay

private struct InstantTouchOverlay: UIViewRepresentable {
	var onBegan: () -> Void
	var onEnded: () -> Void

	func makeCoordinator() -> InstantTouchCoordinator {
		InstantTouchCoordinator(onBegan: onBegan, onEnded: onEnded)
	}

	func makeUIView(context: Context) -> UIView {
		let view = UIView()
		view.backgroundColor = .clear
		view.isUserInteractionEnabled = true

		let recognizer = UILongPressGestureRecognizer(
			target: context.coordinator,
			action: #selector(InstantTouchCoordinator.handleGesture(_:))
		)
		// Zero duration = fires the instant the finger touches the screen,
		// same timing as touchesBegan / Timer callbacks.
		recognizer.minimumPressDuration = 0
		recognizer.cancelsTouchesInView = false
		recognizer.delegate = context.coordinator

		view.addGestureRecognizer(recognizer)
		return view
	}

	func updateUIView(_ uiView: UIView, context: Context) {
		context.coordinator.onBegan = onBegan
		context.coordinator.onEnded = onEnded
	}
}

// MARK: - View modifier

struct InstantTouchModifier: ViewModifier {
	var onBegan: () -> Void
	var onEnded: () -> Void

	func body(content: Content) -> some View {
		content.overlay(
			InstantTouchOverlay(onBegan: onBegan, onEnded: onEnded)
		)
	}
}

extension View {
	func instantTouch(onBegan: @escaping () -> Void, onEnded: @escaping () -> Void) -> some View {
		modifier(InstantTouchModifier(onBegan: onBegan, onEnded: onEnded))
	}
}
