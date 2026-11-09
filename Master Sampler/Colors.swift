//
//  Colors.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 10/04/25.
//

import SwiftUI

struct AppColors {
	static let DARK      = Color(hex: "#1B2027")
	static let DARKER    = Color(hex: "#13171C")
	static let DARKEST   = Color(hex: "#0B0D10")
	static let DARK_TEXT = Color(hex: "#404752")
	
	static let BLACK         = Color(hex: "#181E1F")
	static let BLACK_DARK    = Color(hex: "#151819")
	static let BLACK_DARKER  = Color(hex: "#0E1011")
	static let BLACK_DARKEST = Color(hex: "#090B0B")
	
	static let GRAY         = Color(hex: "#3B4446")
	static let GRAY_LIGHT   = Color(hex: "#4A5456")
	static let GRAY_LIGHTER = Color(hex: "#b0afad")
	static let GRAY_DARK    = Color(hex: "#272B2C")
	
	// Block Text
	static let BLOCK_TEXT_DARK    = Color(hex: "#0B0D10")
	static let BLOCK_TEXT_LIGHT   = Color(hex: "#596375")
	static let BLOCK_TEXT_LIGHTER = Color(hex: "#737f95")
	// .Block Text
	
	// Backgrounds
	static let BG_DARK   = Color(hex: "#11161D")
	static let BG_WHITE  = Color(hex: "#FFFFFF")
	static let BG_GRAY   = Color(hex: "#232830")
	static let BG_RED    = Color(hex: "#d20000")
	static let BG_SILVER = Color(hex: "#929292") // #797979, #ababab, #c4c4c4
	static let BG_GOLDEN = Color(hex: "#bf9b30")
	static let BG_ARMI   = Color(hex: "#4B5320")
	static let BG_AQUA   = Color(hex: "#01366e")
	
	static let BG_NEON_1 = Color(hex: "#CCFF00") // Yellow CCFF00 / FCFF00
	static let BG_NEON_2 = Color(hex: "#00FF28") // Green 00FF28 / 7EFF00 / 35FF00
	static let BG_NEON_3 = Color(hex: "#FF0099") // Fucsia
	static let BG_NEON_4 = Color(hex: "#BB00FF") // Purple
	static let BG_NEON_5 = Color(hex: "#fd4218") // Orange
	static let BG_NEON_6 = Color(hex: "#007cff") // Blue
	// .Backgrounds
	
	// Device Buttons
	/// Off
	static let DEV_BG_OUTER_OFF      = Color(hex: "#13171C")
	static let DEV_BG_MID_OFF        = Color(hex: "#3B4446")
	static let DEV_BG_CENTER_OFF     = Color(hex: "#3B4446")
	static let DEV_BORDER_TOP_OFF    = Color(hex: "#777777")
	static let DEV_BORDER_BOTTOM_OFF = Color(hex: "#1B2027")
	static let DEV_TEXT_OFF          = Color(hex: "#FFFFFF")
	/// .Off

	/// On
	static let DEV_BG_OUTER_ON      = Color(hex: "#ff0000")
	static let DEV_BG_MID_ON        = Color(hex: "#d17303")
	static let DEV_BG_CENTER_ON     = Color(hex: "#fdd630")
	static let DEV_BORDER_TOP_ON    = Color(hex: "#FFBB53")
	static let DEV_BORDER_BOTTOM_ON = Color(hex: "#FA9E0C")
	static let DEV_TEXT_ON          = Color(hex: "#000000")
	/// .On

	/// Green On
	static let DEV_BG_OUTER_GREEN      = Color(hex: "#15A22F")
	static let DEV_BG_MID_GREEN        = Color(hex: "#41D75D")
	static let DEV_BG_CENTER_GREEN     = Color(hex: "#9BFFAD")
	static let DEV_BORDER_TOP_GREEN    = Color(hex: "#C8FFCE")
	static let DEV_BORDER_BOTTOM_GREEN = Color(hex: "#41D75D")
	static let DEV_TEXT_GREEN          = Color(hex: "#000000")
	/// .Green On
	// .Device Buttons
	
	// Mini Buttons
	/// On
	static let MINI_BG_OUTER_ON = Color(hex: "#ff0000")
	static let MINI_BG_INNER_ON = Color(hex: "#fdd630")
	static let MINI_BORDER_ON   = Color(hex: "#FFFFFF")
	static let MINI_TEXT_ON     = Color(hex: "#FFFFFF")
	/// .On

	/// Off
	static let MINI_BG_OUTER_OFF = Color(hex: "#0E1011")
	static let MINI_BG_INNER_OFF = Color(hex: "#181E1F")
	static let MINI_BORDER_OFF   = Color(hex: "#546166")
	static let MINI_TEXT_OFF     = Color(hex: "#546166")
	/// .Off

	/// Green On
	static let MINI_GREEN_ON = Color(hex: "#00ff04")
	/// .Green On
	// .Mini Buttons
	
	// Pad Dark
	static let PAD_DARK              = Color(hex: "#13171D")
	static let PAD_DARK_LIGHT        = Color(hex: "#222833")
	static let PAD_DARK_TEXT_ON      = Color(hex: "#FFFFFF")
	static let PAD_DARK_TEXT_OFF     = Color(hex: "#98A4B7")
	static let PAD_DARK_SHADOW_LIGHT = Color(hex: "#21272F")
	static let PAD_DARK_SHADOW_DARK  = Color(hex: "#161C24")
	// .Pad Dark

	// SK-5
	/// Original
	static let ORANGE_BORDER = Color(hex: "#FFBB53")
	static let ORANGE        = Color(hex: "#FA9E0C") //Color(hex: "#f2b85c")
	static let ORANGE_LIGHT  = Color(hex: "#FFBB53")
	static let ORANGE_DARK   = Color(hex: "#d17303")
	/// Neon
	static let ORANGE_NEON_BORDER = Color(hex: "#FF6237")
	static let ORANGE_NEON        = Color(hex: "#FF3700")
	static let ORANGE_NEON_LIGHT  = Color(hex: "#ff8f47")
	/// Pastel
	static let ORANGE_PASTEL_BORDER = Color(hex: "#ffe6c9")
	static let ORANGE_PASTEL        = Color(hex: "#ffd6a5")
	static let ORANGE_PASTEL_LIGHT  = Color(hex: "#ffe6c9")
	/// Vivid
	static let ORANGE_VIVID_BORDER = Color(hex: "#FF833B")
	static let ORANGE_VIVID_OUT    = Color(hex: "#FF6600")
	static let ORANGE_VIVID_IN     = Color(hex: "#FFF600")
	// .SK-5

	// DD-14
	/// Orignal
	static let GREEN_BORDER = Color(hex: "#46FFF9")
	static let GREEN        = Color(hex: "#00d8c9")//Color(hex: "#16dbd1")
	static let GREEN_LIGHT  = Color(hex: "#46FFF9")
	static let GREEN_DARK   = Color(hex: "#04A0A0")
	/// Neon
	static let GREEN_NEON_BORDER = Color(hex: "#A3FF79")
	static let GREEN_NEON        = Color(hex: "#00ff3d")
	static let GREEN_NEON_LIGHT  = Color(hex: "#8affa5")
	/// Pastel
	static let GREEN_PASTEL_BORDER = Color(hex: "#dfffd9")
	static let GREEN_PASTEL        = Color(hex: "#caffbf")
	static let GREEN_PASTEL_LIGHT  = Color(hex: "#dfffd9")
	/// Vivid
	static let GREEN_VIVID_BORDER = Color(hex: "#00eb88")
	static let GREEN_VIVID_OUT    = Color(hex: "#00ff94")
	static let GREEN_VIVID_IN     = Color(hex: "#baff71")
	// .DD-14

	// DD-55
	/// Original
	static let WHITE_BORDER = Color(hex: "#FFFFFF")
	static let WHITE        = Color(hex: "#D4D6D5")
	static let WHITE_LIGHT  = Color(hex: "#FFFFFF")
	static let WHITE_DARK   = Color(hex: "#ECF0F1")
	/// Neon
	static let WHITE_NEON_BORDER = Color(hex: "#FFFFFF")
	static let WHITE_NEON        = Color(hex: "#DDDDDD")
	static let WHITE_NEON_LIGHT  = Color(hex: "#FFFFFF")
	/// Pastel
	static let WHITE_PASTEL_BORDER = Color(hex: "#FFFFFF")
	static let WHITE_PASTEL        = Color(hex: "#f0f0f0")
	static let WHITE_PASTEL_LIGHT  = Color(hex: "#FFFFFF")
	/// Vivid
	static let WHITE_VIVID_BORDER = Color(hex: "#B5B4B4")
	static let WHITE_VIVID_OUT    = Color(hex: "#919191")
	static let WHITE_VIVID_IN     = Color(hex: "#FFFFFF")
	// .DD-55

	// DJX
	/// Original
	static let BLUE_BORDER = Color(hex: "#09E6FF")
	static let BLUE        = Color(hex: "#09B5FF")
	static let BLUE_LIGHT  = Color(hex: "#09E6FF")
	static let BLUE_DARK   = Color(hex: "#4590BF")
	/// Neon
	static let BLUE_NEON_BORDER = Color(hex: "#2B46FF")
	static let BLUE_NEON        = Color(hex: "#0021ff")
	static let BLUE_NEON_LIGHT  = Color(hex: "#334efe")
	/// Pastel
	static let BLUE_PASTEL_BORDER = Color(hex: "#cefbff")
	static let BLUE_PASTEL        = Color(hex: "#9bf6ff")
	static let BLUE_PASTEL_LIGHT  = Color(hex: "#cefbff")
	/// Vivid
	static let BLUE_VIVID_BORDER = Color(hex: "#0055FF")
	static let BLUE_VIVID_OUT    = Color(hex: "#0022FF")
	static let BLUE_VIVID_IN     = Color(hex: "#00E1FF")
	// .DJX

	// SA-21
	/// Original
	static let YELLOW_BORDER = Color(hex: "#fee785")
	static let YELLOW        = Color(hex: "#fdd630") // #f0c122
	static let YELLOW_LIGHT  = Color(hex: "#fee785")
	static let YELLOW_DARK   = Color(hex: "#D2D521")
	/// Neon
	static let YELLOW_NEON_BORDER = Color(hex: "#E6FFA2")
	static let YELLOW_NEON        = Color(hex: "#e7ff00")
	static let YELLOW_NEON_LIGHT  = Color(hex: "#f8ffb4")
	/// Pastel
	static let YELLOW_PASTEL_BORDER = Color(hex: "#feffdb")
	static let YELLOW_PASTEL        = Color(hex: "#fdffb6")
	static let YELLOW_PASTEL_LIGHT  = Color(hex: "#feffdb")
	/// Vivid
	static let YELLOW_VIVID_BORDER = Color(hex: "#FFEA00")
	static let YELLOW_VIVID_OUT    = Color(hex: "#FFE500")
	static let YELLOW_VIVID_IN     = Color(hex: "#73FF00")
	// .SA-21

	//  DVCL
	/// Original
	static let PURPLE_BORDER = Color(hex: "#b26eff")
	static let PURPLE        = Color(hex: "#9538ff")
	static let PURPLE_LIGHT  = Color(hex: "#b26eff")
	static let PURPLE_DARK   = Color(hex: "#4b00a1")
	/// Neon
	static let PURPLE_NEON_BORDER = Color(hex: "#FF4BF9")
	static let PURPLE_NEON        = Color(hex: "#fe00f6")
	static let PURPLE_NEON_LIGHT  = Color(hex: "#ff6afa")
	/// Pastel
	static let PURPLE_PASTEL_BORDER = Color(hex: "#ffbefe")
	static let PURPLE_PASTEL        = Color(hex: "#fda5fb")
	static let PURPLE_PASTEL_LIGHT  = Color(hex: "#ffbefe")
	/// Vivid
	static let PURPLE_VIVID_BORDER = Color(hex: "#8631FF")
	static let PURPLE_VIVID_OUT    = Color(hex: "#6A00FF")
	static let PURPLE_VIVID_IN     = Color(hex: "#93E4FF")
	// .DVCL

	// DVCZ - CZ-230S
	/// Original
	static let RED_BORDER = Color(hex: "#ff4a4a")
	static let RED        = Color(hex: "#ff0000")
	static let RED_LIGHT  = Color(hex: "#ff4a4a")
	static let RED_DARK   = Color(hex: "#b00000")
	/// Neon
	static let RED_NEON_BORDER = Color(hex: "#FF3A3A")
	static let RED_NEON        = Color(hex: "#ff0000")
	static let RED_NEON_LIGHT  = Color(hex: "#ff5b5b")
	/// Pastel
	static let RED_PASTEL_BORDER = Color(hex: "#ffbaba")
	static let RED_PASTEL        = Color(hex: "#ff9b9b")
	static let RED_PASTEL_LIGTH  = Color(hex: "#ffbaba")
	/// Vivid
	static let RED_VIVID_BORDER = Color(hex: "#FF3C3C")
	static let RED_VIVID_OUT    = Color(hex: "#FF0004")
	static let RED_VIVID_IN     = Color(hex: "#C800FF")
	// .DVCZ - CZ-230S

	static let INDIGO       = Color(hex: "#7273DA")
	static let INDIGO_LIGHT = Color(hex: "#8E90F9")
	static let INDIGO_DARK  = Color(hex: "#585AD6")
	
	static let GREEN2       = Color(hex: "#00c99f")
	static let GREEN2_LIGHT = Color(hex: "#00ffca")
	static let GREEN2_DARK  = Color(hex: "#22B587")
	
	static let FUSCIA       = Color(hex: "#ff00b3")
	static let FUSCIA_LIGHT = Color(hex: "#fa5ccc")
	static let FUSCIA_DARK  = Color(hex: "#b50080")
}
