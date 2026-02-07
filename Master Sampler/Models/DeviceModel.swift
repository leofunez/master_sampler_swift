//
//  DeviceModel.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 10/04/25.
//

import Foundation

enum DeviceModel: String, Codable, CaseIterable {
	case dv5   = "dv5"   // SK-5
	case dv14  = "dv14"  // DD-14
	case dv55  = "dv55"  // DD-55
	case dvj   = "dvj"   // DJX
	case dvmt  = "dvmt"  // MT-500
	case dv21  = "dv21"  // SA-21
	case dvcl  = "dvcl"  // URBAN-CLASSIC
	case dvcz  = "dvcz"  // CZ-230S
	case maker = "maker" // MAKER
	//case dvx   = "dvx" // DTX
}
