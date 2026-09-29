//
//  RepeatLevelEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//
//

public import Foundation
public import CoreData


public typealias RepeatLevelEntCoreDataPropertiesSet = NSSet

extension RepeatLevelEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<RepeatLevelEnt> {
        return NSFetchRequest<RepeatLevelEnt>(entityName: "RepeatLevelEnt")
    }

    @NSManaged nonisolated public var value: Float

}

extension RepeatLevelEnt : Identifiable {

}
