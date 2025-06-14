//
//  setsEnum.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 19/04/25.
//

enum SETS_ENUM: String, CaseIterable {
	case set1 = "set_1"
	case set2 = "set_2"
	case set3 = "set_3"
	case set4 = "set_4"
}

enum DEVICE_SETS_FILES_ENUM: String, CaseIterable {
	case dd14_data_sets = "data_dd14_sets"
	case dd14_t_data_sets = "data_dd14_t_sets"
	
	case dd55_data_sets = "data_dd55_sets"
	case dd55_t_data_sets = "data_dd55_t_sets"
	
	case djx_data_sets = "data_djx_sets"
	case djx_t_data_sets = "data_djx_t_sets"
	
	case sk5_data_sets = "data_sk5_sets"
	case sk5_t_data_sets = "data_sk5_t_sets"
}
