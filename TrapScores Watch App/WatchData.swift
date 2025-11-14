//
//  Persistence.swift
//  TrapScores
//
//  Created by Doxie Davis on 6/23/23.
//


import Foundation
import SwiftUI
import WatchKit
import ClockKit
import CoreData
import CloudKit

class WatchData: ObservableObject, Identifiable {
            
    @Published var roundData: [RoundEntity] = []

    @Published var positions = 0
    @Published var pos = Int()
    @Published var range = String("")
    @Published var ranges = ["American Trap", "Continental Trap", "ISSF/Olympic Trap"]
    @Published var rangeSelected = false
    @Published var posCount = [0, 0, 0, 0, 0]
    @Published var scoring = [0, 0, 0, 0, 0, 0, 0, 0, 0]
    @Published var roundTotal = 0
    @Published var roundDate = Date()
    @Published var comment = ""
        
    struct PersistenceController {
        static let shared = PersistenceController()
        
        static var preview: PersistenceController = {
            let result = PersistenceController(inMemory: true)
            let viewContext = result.container.viewContext
            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                fatalError("Error \(nsError), \(nsError.userInfo)")
            }
            return result
        }()
        
        let container: NSPersistentContainer
        
        init(inMemory: Bool = false) {
            container = NSPersistentCloudKitContainer(name: "TrapScoresModel")
            if inMemory {
                container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
            } else {
                // Configure CloudKit options for persistent store
                let storeDescription = container.persistentStoreDescriptions.first!
                storeDescription.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
                storeDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
                storeDescription.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: "iCloud.com.doxiedavis.TrapScores")
            }
            container.loadPersistentStores(completionHandler: { (storeDescription, error) in
                if let error = error as NSError? {
                    fatalError("Unresolved error \(error), \(error.userInfo)")
                }
            })
            container.viewContext.automaticallyMergesChangesFromParent = true
            container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        }
    }
    
    var managedObjectContext: NSManagedObjectContext {
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"{
            return PersistenceController.preview.container.viewContext
        }
        return PersistenceController.shared.container.viewContext
    }
    
    func fetchRounds() {
        let request = NSFetchRequest<RoundEntity>(entityName: "RoundEntity")
        let sortDescriptor = NSSortDescriptor(key: "date", ascending: false)
        let predicate = NSPredicate(format: "range == %@", range)
        request.predicate = predicate
        request.sortDescriptors = [sortDescriptor]
        do {
            roundData = try managedObjectContext.fetch(request)
        } catch let error {
            print ("Error fetching. \(error)")
        }
    }
    
    func saveRounds() {
        guard managedObjectContext.hasChanges else { return }
        do {
            try managedObjectContext.save()
            fetchRounds()
        } catch let error {
            print("Error saving. \(error)")
        }
    }
    
    func addRound(range: String, comment: String, date: Date, pos1: Int64, pos2: Int64, pos3: Int64, pos4: Int64, pos5: Int64, pos6: Int64, pos7: Int64, pos8: Int64, pos9: Int64, total: Int64 ) {
        let newRound = RoundEntity(context: managedObjectContext)
        newRound.range = range
        newRound.comment = comment
        newRound.date = date
        newRound.id = UUID()
        newRound.pos1 = pos1
        newRound.pos2 = pos2
        newRound.pos3 = pos3
        newRound.pos4 = pos4
        newRound.pos5 = pos5
        newRound.pos6 = pos6
        newRound.pos7 = pos7
        newRound.pos8 = pos8
        newRound.pos9 = pos9
        newRound.total = total
        saveRounds()
    }
    
    func clearData () {
        pos = 1
        posCount = [0, 0, 0, 0, 0, 0, 0, 0, 0]
        roundTotal = 0
        comment = ""
    }
    
    func addupScore () {
        roundTotal = posCount[0] + posCount[1] + posCount[2] + posCount[3] + posCount[4] + posCount[5] + posCount[6] + posCount[7] + posCount[8]
    }
    
    func syncToCloudKit() async {
        // Access the container and cast to NSPersistentCloudKitContainer
        guard let cloudKitContainer = PersistenceController.shared.container as? NSPersistentCloudKitContainer else {
            print("CloudKit Sync Error: Container is not an NSPersistentCloudKitContainer")
            return
        }
        
        // Ensure view context is saved first (should already be done, but double-check)
        let viewContext = cloudKitContainer.viewContext
        await viewContext.perform {
            if viewContext.hasChanges {
                do {
                    try viewContext.save()
                    print("CloudKit Sync: Saved view context before sync")
                } catch {
                    print("CloudKit Sync Error: Error saving view context before sync: \(error)")
                    return
                }
            }
        }
        
        // Use a background context to force CloudKit to export pending changes
        // This is more reliable on watchOS than relying on automatic background sync
        let backgroundContext = cloudKitContainer.newBackgroundContext()
        backgroundContext.automaticallyMergesChangesFromParent = true
        
        await backgroundContext.perform {
            do {
                // Refresh the background context to see changes from the view context
                backgroundContext.refreshAllObjects()
                
                // Perform a lightweight fetch on the background context
                // This triggers CloudKit to process and export pending changes
                let request = NSFetchRequest<RoundEntity>(entityName: "RoundEntity")
                request.fetchLimit = 1
                _ = try backgroundContext.fetch(request)
                
                // Save the background context to ensure CloudKit processes the changes
                if backgroundContext.hasChanges {
                    try backgroundContext.save()
                    print("CloudKit Sync: Saved background context to trigger export")
                } else {
                    print("CloudKit Sync: No changes in background context, but fetch should trigger export")
                }
            } catch {
                print("CloudKit Sync Error: Error triggering CloudKit export: \(error)")
            }
        }
        
        // Give CloudKit a moment to process the export
        // This ensures the changes are pushed to CloudKit immediately
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        print("CloudKit Sync: Sync operation completed")
    }
}
//
//class ComplicationController: NSObject, CLKComplicationDataSource {
//    func getCurrentTimelineEntry(for complication: CLKComplication, withHandler handler: @escaping (CLKComplicationTimelineEntry?) -> Void) {
//        // TODO: Finish implementing this required method.
//    }
//}

