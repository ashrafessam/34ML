//
//  LocationCacheHelper.swift
//  34ML
//
//  Created by Ashraf on 27/10/2025.
//

import Foundation

class LocationCacheManager {
    static let shared = LocationCacheManager()
    private let defaults = UserDefaults.standard
    private let key = "cachedLocations"
    
    private var cache: [String: String] {
        get {
            (defaults.dictionary(forKey: key) as? [String: String]) ?? [:]
        }
        set {
            defaults.set(newValue, forKey: key)
        }
    }
    
    func saveLocation(for id: String, name: String) {
        var current = cache
        current[id] = name
        cache = current
    }
    
    func getLocation(for id: String) -> String? {
        return cache[id]
    }
}
