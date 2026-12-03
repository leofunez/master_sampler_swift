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
//  touch termination (onTouchEnded) with a guaranteed .ended/.cancelled
//  signal, which the double-sound guard uses to release held state.
//
//  Usage:
//    .instantTouch(onBegan: { ... }, onEnded: { ... },
//                  onTouchEnded: { ... })
//  onTouchEnded is optional and only fires when provided.

import SwiftUI
import UIKit

// MARK: - Deterministic touch tracker

// Complements UILongPressGestureRecognizer with guaranteed lifecycle
// callbacks: .began fires at touchesBegan, .ended/.cancelled when the
// touch truly terminates — even if the system takes the touch away.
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
	var onTouchEnded: (() -> Void)?
	var debugID: String = ""
	var didLogFrame: Bool = false

	init(
		onBegan: @escaping () -> Void,
		onEnded: @escaping () -> Void,
		onTouchEnded: (() -> Void)? = nil
	) {
		self.onBegan = onBegan
		self.onEnded = onEnded
		self.onTouchEnded = onTouchEnded
	}

	@objc func handleGesture(_ recognizer: UILongPressGestureRecognizer) {
		switch recognizer.state {
		case .began:
			if recognizer.state == .began {
				let loc = recognizer.location(in: nil)
				let winFrame = recognizer.view.map { $0.convert($0.bounds, to: nil) } ?? .zero
				NSLog("👆 [%@] longpress began win=%@ overlayWin=%@",
					  debugID, "\(loc)", "\(winFrame)")
			}
			onBegan()
		case .ended, .cancelled, .failed:
			onEnded()
		default:
			break
		}
	}

	// Fires onTouchEnded when the touch terminates — .ended when the
	// finger lifts, .cancelled when the system takes the touch away. Both
	// must clean up: without .cancelled a pad could stay stuck "pressed"
	// forever after an interrupted touch.
	@objc func handleTrack(_ recognizer: TouchTrackRecognizer) {
		switch recognizer.state {
		case .began:
			if let windowLoc = recognizer.trackedLocation(in: nil) {
				let winFrame = recognizer.view.map { $0.convert($0.bounds, to: nil) } ?? .zero
				NSLog("🎧 [%@] began win=%@ overlayWin=%@",
					  debugID, "\(windowLoc)", "\(winFrame)")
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
	// (UILongPress for tap/repeat + TouchTrack): without it, whichever
	// recognized first could silently fail the other.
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

private final class OverlayTouchView: UIView {
	var debugID: String = ""
	private var didLogFrame = false

	override func layoutSubviews() {
		super.layoutSubviews()
		if !didLogFrame, window != nil, bounds.width > 0 {
			didLogFrame = true
			let winFrame = convert(bounds, to: nil)
			NSLog("📐 [%@] overlayWin=%@", debugID, "\(winFrame)")
			DispatchQueue.main.async { [weak self] in
				guard let self, let window = self.window else { return }
				let localCenter = CGPoint(x: self.bounds.midX, y: self.bounds.midY)
				let winCenter = window.convert(localCenter, from: self)
				let hit = window.hitTest(winCenter, with: nil)
				let hitID = (hit as? OverlayTouchView)?.debugID ?? String(describing: type(of: hit))
				NSLog("🎯 [%@] center %@ -> hit=%@", self.debugID, "\(winCenter)", hitID)
			}
		}
	}
}

private struct InstantTouchOverlay: UIViewRepresentable {
	var onBegan: () -> Void
	var onEnded: () -> Void
	var onTouchEnded: (() -> Void)?
	var debugID: String = ""

	func makeCoordinator() -> InstantTouchCoordinator {
		InstantTouchCoordinator(
			onBegan: onBegan,
			onEnded: onEnded,
			onTouchEnded: onTouchEnded
		)
	}

	func makeUIView(context: Context) -> UIView {
		let view = OverlayTouchView()
		view.backgroundColor = .clear
		view.isUserInteractionEnabled = true
		view.debugID = debugID
		context.coordinator.debugID = debugID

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

		// Touch tracking — deterministic ended/cancelled events. Attached
		// to EVERY pad: the .ended/.cancelled signal is what reliably
		// releases HeldPadsState, so a spurious UILongPress .cancelled can
		// never leave a pad half-released and let a second touch replay it.
		// Lightweight: it only tracks the first touch.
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
		context.coordinator.onTouchEnded = onTouchEnded
		context.coordinator.debugID = debugID
		(uiView as? OverlayTouchView)?.debugID = debugID
	}
}

// MARK: - View modifier

struct InstantTouchModifier: ViewModifier {
	var onBegan: () -> Void
	var onEnded: () -> Void
	var onTouchEnded: (() -> Void)?
	var debugID: String = ""

	func body(content: Content) -> some View {
		content.overlay(
			InstantTouchOverlay(
				onBegan: onBegan,
				onEnded: onEnded,
				onTouchEnded: onTouchEnded,
				debugID: debugID
			)
		)
	}
}

extension View {
	func instantTouch(
		onBegan: @escaping () -> Void,
		onEnded: @escaping () -> Void,
		onTouchEnded: (() -> Void)? = nil,
		debugID: String = ""
	) -> some View {
		modifier(
			InstantTouchModifier(
				onBegan: onBegan,
				onEnded: onEnded,
				onTouchEnded: onTouchEnded,
				debugID: debugID
			)
		)
	}
}
