//
//  HomeViewModel.swift
//  34ML
//
//  Created by Ashraf on 26/10/2025.
//

import Foundation
import SwiftUI

@MainActor
class HomeViewModel: ObservableObject {
    @Published var recommendedExperiences: [Datum] = []
    @Published var mostRecentExperiences: [Datum] = []
    @Published var searchResults: [Datum] = []
    
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    private let cacheURL: URL = {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("experiences_cache.json")
    }()
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        if let cache = loadCache() {
            self.recommendedExperiences = cache.recommended
            self.mostRecentExperiences = cache.mostRecent
        }
        
        do {
            try await fetchRecommendedExperiencesOnline()
            try await fetchMostRecentExperiencesOnline()
        } catch {
            if recommendedExperiences.isEmpty && mostRecentExperiences.isEmpty {
                errorMessage = "No internet connection and no cached data."
            }
        }
        
        isLoading = false
    }
    
    func getImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        let fileName = urlString.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? "image"
        let cacheURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(fileName)
        
        if let image = UIImage(contentsOfFile: cacheURL.path) {
            completion(image)
            return
        }
        
        guard let url = URL(string: urlString) else { completion(nil); return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            guard let data = data, let image = UIImage(data: data) else { completion(nil); return }
            try? data.write(to: cacheURL)
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }
    
    private func fetchRecommendedExperiencesOnline() async throws {
        let urlString = "https://www.aroundegypt.34ml.com/api/v2/experiences?filter[recommended]=true"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else { throw URLError(.badServerResponse) }
        
        let decoder = JSONDecoder()
        let responseData = try decoder.decode(Experience.self, from: data)
        self.recommendedExperiences = responseData.data ?? []
        saveCache()
    }
    
    private func fetchMostRecentExperiencesOnline() async throws {
        let urlString = "https://www.aroundegypt.34ml.com/api/v2/experiences"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else { throw URLError(.badServerResponse) }
        
        let decoder = JSONDecoder()
        let responseData = try decoder.decode(Experience.self, from: data)
        self.mostRecentExperiences = responseData.data ?? []
        saveCache()
    }
    func searchExperiences(query: String) async {
        guard !query.isEmpty else {
            searchResults = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://www.aroundegypt.34ml.com/api/v2/experiences?filter[title]=\(encodedQuery)"
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(Experience.self, from: data)
            DispatchQueue.main.async {
                self.searchResults = decoded.data ?? []
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to load search results: \(error.localizedDescription)"
            }
        }
        
        DispatchQueue.main.async {
            self.isLoading = false
        }
    }
    
    private func saveCache() {
        let cache = CacheData(recommended: recommendedExperiences, mostRecent: mostRecentExperiences)
        if let data = try? JSONEncoder().encode(cache) {
            try? data.write(to: cacheURL)
        }
    }
    
    private func loadCache() -> CacheData? {
        guard let data = try? Data(contentsOf: cacheURL) else { return nil }
        return try? JSONDecoder().decode(CacheData.self, from: data)
    }
    
    func likeExperience(experienceId: String, completion: @escaping (Int?) -> Void) {
        guard let url = URL(string: "https://www.aroundegypt.34ml.com/api/v2/experiences/\(experienceId)/like") else {
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Like request failed: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200,
                  let data = data else {
                completion(nil)
                return
            }
            
            do {
                let decodedResponse = try JSONDecoder().decode(LikedModel.self, from: data)
                completion(decodedResponse.data)
            } catch {
                print("❌ Decoding error: \(error.localizedDescription)")
                completion(nil)
            }
        }.resume()
    }
    
}

struct CacheData: Codable {
    let recommended: [Datum]
    let mostRecent: [Datum]
}
