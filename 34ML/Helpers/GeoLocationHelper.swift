//
//  GeoLocationHelper.swift
//  34ML
//
//  Created by Ashraf on 27/10/2025.
//

import SwiftUI
import CoreLocation

func getLocationName(latitude: Double, longitude: Double, completion: @escaping (String?) -> Void) {
    let location = CLLocation(latitude: latitude, longitude: longitude)
    let geocoder = CLGeocoder()
    
    geocoder.reverseGeocodeLocation(location) { placemarks, error in
        if let error = error {
            print("Reverse geocoding failed: \(error.localizedDescription)")
            completion(nil)
            return
        }
        
        if let placemark = placemarks?.first {
            let city = placemark.locality
            let country = placemark.country
            let name = [city, country].compactMap { $0 }.joined(separator: ", ")
            completion(name)
        } else {
            completion(nil)
        }
    }
}

