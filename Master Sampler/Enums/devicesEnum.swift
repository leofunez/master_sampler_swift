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
	case dd14_data = "data_dd14"
	case dd55_data = "data_dd55"
	case dd9_data = "data_dd9"
	case djx_data = "data_djx"
	case dtx_data = "data_dtx"
	case sk5_data = "data_sk5"
	case sa21_data = "data_sa21"
	case mt500_data = "data_mt500"
	case cz230s_data = "data_cz230s"
	case reggae_data = "data_reggae"
}
