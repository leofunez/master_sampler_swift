//
//  VolumeEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//
//

public import Foundation
public import CoreData


public typealias VolumeEntCoreDataPropertiesSet = NSSet

extension VolumeEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<VolumeEnt> {
        return NSFetchRequest<VolumeEnt>(entityName: "VolumeEnt")
    }

    @NSManaged nonisolated public var value: Float

}

extension VolumeEnt : Identifiable {

}
