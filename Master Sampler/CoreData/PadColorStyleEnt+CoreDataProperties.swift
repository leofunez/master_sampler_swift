//
//  PadColorStyleEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 1/10/26.
//
//

public import Foundation
public import CoreData


public typealias PadColorStyleEntCoreDataPropertiesSet = NSSet

extension PadColorStyleEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PadColorStyleEnt> {
        return NSFetchRequest<PadColorStyleEnt>(entityName: "PadColorStyleEnt")
    }

    @NSManaged nonisolated public var value: String?

}

extension PadColorStyleEnt : Identifiable {

}
