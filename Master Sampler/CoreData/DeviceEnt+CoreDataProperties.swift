//
//  DeviceEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 9/06/25.
//
//

import Foundation
import CoreData


extension DeviceEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<DeviceEnt> {
        return NSFetchRequest<DeviceEnt>(entityName: "DeviceEnt")
    }

    @NSManaged public var name: String?

}

extension DeviceEnt : Identifiable {

}
