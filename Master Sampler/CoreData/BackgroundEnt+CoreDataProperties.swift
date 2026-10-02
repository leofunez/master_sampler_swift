//
//  BackgroundEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 2/10/26.
//
//

public import Foundation
public import CoreData


public typealias BackgroundEntCoreDataPropertiesSet = NSSet

extension BackgroundEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BackgroundEnt> {
        return NSFetchRequest<BackgroundEnt>(entityName: "BackgroundEnt")
    }

    @NSManaged nonisolated public var value: String?

}

extension BackgroundEnt : Identifiable {

}
