//
//  BackgroundImageEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 16/10/26.
//
//

public import Foundation
public import CoreData


public typealias BackgroundImageEntCoreDataPropertiesSet = NSSet

extension BackgroundImageEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<BackgroundImageEnt> {
        return NSFetchRequest<BackgroundImageEnt>(entityName: "BackgroundImageEnt")
    }

    @NSManaged nonisolated public var value: String?

}

extension BackgroundImageEnt : Identifiable {

}
