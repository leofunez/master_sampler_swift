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
	case dv14_data_sets   = "data_dv14_sets"
	case dv14_t_data_sets = "data_dv14_t_sets"
	
	case dv55_data_sets   = "data_dv55_sets"
	case dv55_t_data_sets = "data_dv55_t_sets"
	
	case dvj_data_sets    = "data_dvj_sets"
	case dvj_t_data_sets  = "data_dvj_t_sets"
	
	case dv5_data_sets    = "data_dv5_sets"
	case dv5_t_data_sets  = "data_dv5_t_sets"
}
