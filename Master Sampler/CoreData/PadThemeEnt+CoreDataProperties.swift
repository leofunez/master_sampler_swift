//
//  PadThemeEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 29/09/26.
//
//

public import Foundation
public import CoreData


public typealias PadThemeEntCoreDataPropertiesSet = NSSet

extension PadThemeEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PadThemeEnt> {
        return NSFetchRequest<PadThemeEnt>(entityName: "PadThemeEnt")
    }

    @NSManaged nonisolated public var value: String?

}

extension PadThemeEnt : Identifiable {

}
