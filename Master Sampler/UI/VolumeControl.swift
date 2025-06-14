//
//  VolumeControl.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 13/04/25.
//

import SwiftUI

enum VolumeStyle: String, CaseIterable {
	case shadow = "shadow"
	case flat = "flat"
	case lines = "lines"
}

struct VolumeControl: View {
	var height: CGFloat = 100
	var style: VolumeStyle = .flat
	var text: String = "Volume"
	
	let width: CGFloat = 4
	let axis: Axis = .vertical
	
	@State var dragging: CGFloat = 0
	@State var startDragging: CGFloat = 0
	
	@Binding var value: Float
	@Binding var isTapped: Bool
	
	func updateDragging(gesture: DragGesture.Value) {
		if axis == .horizontal {
			let newValue = startDragging + gesture.translation.width
			dragging = newValue <= 0 ? 0 : min(newValue, maxDragDistance())
		} else {
			let newValue = startDragging + gesture.translation.height
			dragging = newValue >= 0 ? 0 : max(newValue, -maxDragDistance())
		}
	}
	
	func maxDragDistance() -> CGFloat {
		return axis == .horizontal
		? width - height
		: height - width - 12
	}
	
	func gradientColors() -> [Color] {
		let progress = axis == .horizontal
		? min(max(dragging / maxDragDistance(), 0), 1)
		: min(max(-dragging / maxDragDistance(), 0), 1)
		
		/*
		let topColor = Color(red:progress, green: 1.0, blue: 1.0 - progress)
		let bottomColor = Color(red: progress, green: progress * 0.4, blue: 1.0 - progress)
		*/
		
		let bottomColor = Color(red: progress, green: progress * 0.4, blue: 1.0 - progress)
		
		return [.green, .green, bottomColor]
	}
	
	var body: some View {
		ZStack {
			// Slider
			ZStack {
				// BG
				Capsule()
					.frame(width: width, height: height)
					.frame(
						maxWidth: .infinity,
						maxHeight: .infinity,
						alignment: axis == .horizontal ? .leading : .bottom
					)
					.foregroundStyle(.black)
				// .BG
				
				// Progress
				Capsule()
					.frame(
						width: axis == .horizontal
						? max(0, dragging + height)
						: 1,
						
						height: axis == .vertical
						? max(0, -dragging + width)
						: height
					)
					.frame(
						maxWidth: .infinity,
						maxHeight: .infinity,
						alignment: axis == .horizontal ? .leading : .bottom
					)
					.foregroundStyle(
						LinearGradient(
							gradient: Gradient(colors: gradientColors()),
							startPoint: axis == .horizontal ? .leading : .bottom,
							endPoint: axis == .horizontal ? .trailing : .top
						)
					)
					.glow(color: .green)
				// .Progress
			}
			.frame(width: width, height: height)
			.overlay(alignment: axis == .horizontal ? .leading : .bottom) {
				// Drag Control
				RoundedRectangle(cornerRadius: 2)
					.frame(
						width: width * 8,
						height: width * 4
					)
					.foregroundStyle(
						LinearGradient(
							colors: [
								AppColors.DARK,
								AppColors.DARKER
							],
							startPoint: .top,
							endPoint: .bottom
						)
					)
					.shadow(color: .black, radius: 2, x: 0, y: 0)
					.overlay(
						ZStack {
							// Middle line
							HStack(spacing: 0) {
								Rectangle()
									.fill(AppColors.DARK)
									.frame(width: 3, height: 2)
								
								Rectangle()
									.fill(.white)
									.frame(maxWidth: .infinity, maxHeight: 2)
									.overlay(
										Rectangle()
											.stroke(AppColors.DARK, lineWidth: 1)
									)
								
								Rectangle()
									.fill(AppColors.DARK)
									.frame(width: 3, height: 2)
							}
							// .Middle line
							
							// Border
							RoundedRectangle(cornerRadius: 2)
								.stroke(
									LinearGradient(
										colors: [
											AppColors.DARK,
											AppColors.GRAY_DARK
										],
										startPoint: .top,
										endPoint: .bottom
									),
									lineWidth: 1
								)
							// .Border
							
							CText(
								text: "\(Int(value * 100))%",
								size: 10,
								color: .white,
								weight: .bold
							)
							.offset(x: 30, y: 0)
						}
					)
					.offset(
						x: axis == .horizontal ? dragging : 0,
						y: axis == .vertical ? dragging : 0
					)
					.gesture(
						DragGesture()
							.onChanged{ gesture in
								updateDragging(gesture: gesture)
								value = axis == .horizontal
								? Float(dragging / maxDragDistance())
								: Float(-dragging / maxDragDistance())
							}
							.onEnded{ _ in
								startDragging = dragging
							}
					)
				// .Drag Control
			}
			// .Slider
		}
		.padding(10)
		.frame(width: height, height: height)
		.onAppear {
			let clamped = CGFloat(min(max(value, 0), 1))
			let distance = clamped * maxDragDistance()

			dragging = axis == .horizontal ? distance : -distance
			startDragging = dragging
		}
	}
}
