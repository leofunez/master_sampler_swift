//
//  devicesEnum.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 14/04/25.
//

enum DEVICES_ENUMS: String {
	case ALL = "All Devices"
	case DD14 = "Yamaha DD-14"
	case DD55 = "Yamaha DD-55"
	case SK5 = "Casio SK-5"
	case DJX = "Yamaha DJX"
}

enum DEVICES_FILES_ENUM: String, CaseIterable {
	case dv14_data = "data_dv14"
	case dv55_data = "data_dv55"
	case dvj_data  = "data_dvj"
	case dv5_data  = "data_dv5"
	case dv21_data = "data_dv21"
	case dvmt_data = "data_dvmt"
	case dvcz_data = "data_dvcz"
	case dvcl_data = "data_dvcl"
	// case dv9_data  = "data_dv9"
	// case dvx_data  = "data_dvx"
}
