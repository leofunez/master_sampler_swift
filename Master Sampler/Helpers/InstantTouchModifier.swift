//
//  InstantTouchModifier.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 24/10/26.
//
//  Installs two UIKit recognizers directly on the hosting UIView:
//  a UILongPressGestureRecognizer (minimumPressDuration: 0) for the
//  tap/repeat path — it fires at touchesBegan, the first touch event
//  iOS delivers, before SwiftUI's gesture disambiguation pipeline runs
//  (this is why repeat feels instant while a DragGesture tap feels
//  delayed) — plus a TouchTrackRecognizer that additionally reports
//  touch-down (onTouchBegan) and every movement (onMoved) with the
//  touch location, which the MakerView gliss feature relies on.
//
//  Usage:
//    .instantTouch(onBegan: { ... }, onEnded: { ... },
//                  onTouchBegan: { ... }, onTouchEnded: { ... },
//                  onMoved: { location in ... })
//  The three onTouch*/onMoved hooks are optional and only attached when
//  provided — they exist for MakerView's gliss feature.

import SwiftUI
import UIKit

// MARK: - Deterministic touch tracker (gliss)

// Complements UILongPressGestureRecognizer with guaranteed .changed
// callbacks: .began fires at touchesBegan and every subsequent movement
// produces a .changed, even after the finger leaves the view's bounds.
// It always follows the FIRST touch of the sequence, so multi-finger
// input doesn't move the reported location around.
private final class TouchTrackRecognizer: UIGestureRecognizer {
	private weak var trackedTouch: UITouch?

	override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
		super.touchesBegan(touches, with: event)
		if trackedTouch == nil {
			trackedTouch = touches.first
		}
		if state == .possible {
			state = .began
		}
	}

	override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
		super.touchesMoved(touches, with: event)
		guard touches.contains(where: { $0 === trackedTouch }) else { return }
		if state == .began || state == .changed {
			state = .changed
		}
	}

	override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
		super.touchesEnded(touches, with: event)
		guard touches.contains(where: { $0 === trackedTouch }) else { return }
		if state == .began || state == .changed {
			state = .ended
		}
	}

	override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
		super.touchesCancelled(touches, with: event)
		// Only end the sequence if the tracked touch itself was cancelled —
		// a second finger's cancellation must not tear down the first.
		guard touches.contains(where: { $0 === trackedTouch }) else { return }
		if state == .began || state == .changed {
			state = .cancelled
		}
	}

	override func reset() {
		super.reset()
		trackedTouch = nil
	}

	// Location of the tracked touch in the given view's coordinate space.
	func trackedLocation(in view: UIView?) -> CGPoint? {
		trackedTouch?.location(in: view)
	}
}

// MARK: - Recognizer delegate + coordinator

private final class InstantTouchCoordinator: NSObject, UIGestureRecognizerDelegate {
	var onBegan: () -> Void
	var onEnded: () -> Void
	var onTouchBegan: (() -> Void)?
	var onTouchEnded: (() -> Void)?
	var onMoved: ((CGPoint) -> Void)?

	init(
		onBegan: @escaping () -> Void,
		onEnded: @escaping () -> Void,
		onTouchBegan: (() -> Void)? = nil,
		onTouchEnded: (() -> Void)? = nil,
		onMoved: ((CGPoint) -> Void)? = nil
	) {
		self.onBegan = onBegan
		self.onEnded = onEnded
		self.onTouchBegan = onTouchBegan
		self.onTouchEnded = onTouchEnded
		self.onMoved = onMoved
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

	// Gliss tracking: records the pad the touch started on (onTouchBegan),
	// reports every movement with the location inside this pad (onMoved),
	// and fires onTouchEnded when the touch terminates — .ended when the
	// finger lifts, .cancelled when the system takes the touch away. Both
	// must clean up: without .cancelled a pad could stay stuck "pressed"
	// forever after an interrupted touch.
	@objc func handleTrack(_ recognizer: TouchTrackRecognizer) {
		switch recognizer.state {
		case .began:
			if let location = recognizer.trackedLocation(in: recognizer.view) {
				let frame = recognizer.view?.frame ?? .zero
				NSLog("🎧 touch began at %@ in overlay %@",
					  "\(location)", "\(frame)")
			}
			onTouchBegan?()
		case .changed:
			if let location = recognizer.trackedLocation(in: recognizer.view) {
				onMoved?(location)
			}
		case .ended, .cancelled:
			onTouchEnded?()
		default:
			break
		}
	}

	// Allow this recognizer to fire simultaneously with SwiftUI's own
	// gesture recognizers (e.g. scroll, drag) so nothing is blocked.
	// This also covers the two recognizers installed on the same overlay
	// (UILongPress for tap/repeat + TouchTrack for gliss): without it,
	// whichever recognized first could silently fail the other.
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
	var onTouchBegan: (() -> Void)?
	var onTouchEnded: (() -> Void)?
	var onMoved: ((CGPoint) -> Void)?

	func makeCoordinator() -> InstantTouchCoordinator {
		InstantTouchCoordinator(
			onBegan: onBegan,
			onEnded: onEnded,
			onTouchBegan: onTouchBegan,
			onTouchEnded: onTouchEnded,
			onMoved: onMoved
		)
	}

	func makeUIView(context: Context) -> UIView {
		let view = UIView()
		view.backgroundColor = .clear
		view.isUserInteractionEnabled = true

		// Tap / repeat path — proven UILongPress (min duration 0).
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

		// Touch tracking — deterministic began/changed/ended events with
		// locations. Attached to EVERY pad: the .ended/.cancelled signal is
		// what reliably releases HeldPadsState, so a spurious UILongPress
		// .cancelled can never leave a pad half-released and let a second
		// touch replay it. Lightweight: it only tracks the first touch.
		let track = TouchTrackRecognizer(
			target: context.coordinator,
			action: #selector(InstantTouchCoordinator.handleTrack(_:))
		)
		track.cancelsTouchesInView = false
		track.delegate = context.coordinator

		view.addGestureRecognizer(track)
		return view
	}

	func updateUIView(_ uiView: UIView, context: Context) {
		context.coordinator.onBegan = onBegan
		context.coordinator.onEnded = onEnded
		context.coordinator.onTouchBegan = onTouchBegan
		context.coordinator.onTouchEnded = onTouchEnded
		context.coordinator.onMoved = onMoved
	}
}

// MARK: - View modifier

struct InstantTouchModifier: ViewModifier {
	var onBegan: () -> Void
	var onEnded: () -> Void
	var onTouchBegan: (() -> Void)?
	var onTouchEnded: (() -> Void)?
	var onMoved: ((CGPoint) -> Void)?

	func body(content: Content) -> some View {
		content.overlay(
			InstantTouchOverlay(
				onBegan: onBegan,
				onEnded: onEnded,
				onTouchBegan: onTouchBegan,
				onTouchEnded: onTouchEnded,
				onMoved: onMoved
			)
		)
	}
}

extension View {
	func instantTouch(
		onBegan: @escaping () -> Void,
		onEnded: @escaping () -> Void,
		onTouchBegan: (() -> Void)? = nil,
		onTouchEnded: (() -> Void)? = nil,
		onMoved: ((CGPoint) -> Void)? = nil
	) -> some View {
		modifier(
			InstantTouchModifier(
				onBegan: onBegan,
				onEnded: onEnded,
				onTouchBegan: onTouchBegan,
				onTouchEnded: onTouchEnded,
				onMoved: onMoved
			)
		)
	}
}
