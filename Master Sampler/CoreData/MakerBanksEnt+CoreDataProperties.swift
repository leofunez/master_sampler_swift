//
//  MakerBanksEnt+CoreDataProperties.swift
//  Master Sampler
//
//  Created by Leonardo Funez on 9/06/25.
//
//

import Foundation
import CoreData


extension MakerBanksEnt {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MakerBanksEnt> {
        return NSFetchRequest<MakerBanksEnt>(entityName: "MakerBanksEnt")
    }

    @NSManaged public var sounds: Data?

}

extension MakerBanksEnt : Identifiable {

}
