//
//  MakerAddView.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 4/05/25.
//

import SwiftUI
import AVFoundation

class MakerPlayer {
	var audioPlayer: AVAudioPlayer?
}

struct MakerAddView: View {
	@Binding var isPresented: Bool
	@Binding var selectedSound: SoundModel
	@StateObject private var loader = SoundsLoader()
	
	@State private var player = MakerPlayer()
	@State var selectedOption: DeviceModel = .sk5
	@State var allSounds: [String: [SoundModel]] = [:]
	
	let isTablet: Bool = UIDevice.current.userInterfaceIdiom == .pad
	let options: [DeviceModel] = DeviceModel.allCases
	
	func loadAllSounds() {
		allSounds = loader.loadAllSounds()
	}
	
	func addSound(sound: SoundModel) {
		selectedSound = sound
	}
	
	func playSound(sound: SoundModel) {
		guard let url = Bundle.main.url(forResource: sound.name, withExtension: "mp3") else {
			print("Sound file \(sound.name).mp3 not found.")
			return
		}
		
		do {
			player.audioPlayer = try AVAudioPlayer(contentsOf: url)
			player.audioPlayer?.volume = Float(sound.volume) / 10.0
			player.audioPlayer?.play()
		} catch {
			print("Failed to play sound: \(error.localizedDescription)")
		}
	}
	
	var body: some View {
		VStack (spacing: 20) {
			// Header
			HStack {
				CText(
					text: "Add New Sound",
					size: isTablet ? 14 : 12,
					color: .white,
					weight: .bold
				)
				
				Spacer()
				
				Button(action: {
					isPresented.toggle()
				}, label: {
					HStack(spacing: 5) {
						CText(
							text: "Close",
							size: isTablet ? 12 : 10,
							color: .white,
							weight: .regular
						)
						
						Image(systemName: "xmark")
							.foregroundColor(.white)
							.font(
								.system(
									size: isTablet ? 12 : 10,
									weight: .medium
								)
							)
					}
				})
				.padding(10)
				.background(
					RoundedRectangle(cornerRadius: 4)
						.fill(AppColors.DARKER)
				)
			}
			.padding(.horizontal, 20)
			// .Header
			
			// Body
			VStack (spacing: 30) {
				// Tab Buttons
				ScrollView(.horizontal, showsIndicators: false) {
					HStack (spacing: 0) {
						ForEach(options, id: \.self) { device in
							if device.rawValue != "maker" {
								// Text instead of Button to be able to scroll when item is tapped
								VStack {
									CText(
										text: "\(device)",
										size: isTablet ? 14 : 12,
										color: .white.opacity(
											selectedOption == device
											? 1
											: 0.3
										),
										weight: .regular
									)
								}
								.padding(.vertical, 20)
								.padding(.horizontal, 16)
								.contentShape(Rectangle())
								.overlay(
									Rectangle()
										.frame(height: selectedOption == device ? 2 : 0)
										.foregroundStyle(.white),
									
									alignment: .bottom
								)
								.onTapGesture {
									selectedOption = device
								}
							}
						}
					}
					.overlay(
						Rectangle()
							.frame(height: 1)
							.foregroundStyle(AppColors.GRAY_DARK),
						
						alignment: .bottom
					)
				}
				// .Tab Buttons
				
				// Tabs Content
				VStack (alignment: .leading) {
					let currentSounds = allSounds[selectedOption.rawValue] ?? []
					CText(
						text: "\(currentSounds.count) sounds",
						size: isTablet ? 12 : 10,
						color: .white,
						weight: .regular
					)
					
					ScrollView (showsIndicators: false) {
						VStack(spacing: 0) {
							ForEach(
								0..<currentSounds.count,
								id: \.self
							) { index in
								// Add 0 to index
								let rowNumber = index <= 8
								? "0\(index + 1)."
								: "\(index + 1)."
								
								let currentSound = currentSounds[index]
								
								// Sound Row
								HStack (spacing: 15) {
									// Index
									CText(
										text: rowNumber,
										size: isTablet ? 12 : 10,
										color: .white,
										weight: .regular
									)
									// .Index
									
									HStack (spacing: 15) {
										// Play
										Image(systemName: "play.fill")
											.foregroundColor(.white)
											.font(.system(size: 12))
										// .Play
										
										// Name
										CText(
											text: "\(currentSound.text)",
											size: isTablet ? 13 : 11,
											color: .white,
											weight: .regular
										)
										// .Name
									}
									.padding(.trailing, 20)
									.simultaneousGesture(
										DragGesture(minimumDistance: 0)
											.onChanged { _ in
												playSound(sound: currentSound)
											}
									)

									Spacer()
									
									// Add
									HStack(spacing: 5) {
										CText(
											text: "Add",
											size: isTablet ? 13 : 11,
											color: .white,
											weight: .bold
										)
										
										Image(systemName: "plus")
											.foregroundColor(.white)
											.font(.system(size: 10))
									}
									.frame(minHeight: 45)
									.padding(.horizontal, 10)
									.contentShape(Rectangle())
									.onTapGesture {
										isPresented.toggle()
										addSound(sound: currentSound)
									}
									// .Add
								}
								// .Sound Row
							}
							//.background(AppColors.BLACK_DARK)
						}
					}
				}
				.padding(.horizontal, 20)
				// .Tabs Content
			}
			// .Body
			
			Spacer()
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.padding(.top, 20)
		.background(AppColors.BLACK_DARK)
		.onAppear() {
			loadAllSounds()
		}
	}
}
