//
//  ExperienceViewModel.swift
//  34ML
//
//  Created by Ashraf on 28/10/2025.
//

import Foundation

@MainActor
class ExperienceDetailViewModel: ObservableObject {
    
    @Published var experienceDetails: ExperienceDetails?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func fetchExperience(by id: String) async {
        guard let url = URL(string: "https://www.aroundegypt.34ml.com/api/v2/experiences/\(id)") else {
            errorMessage = "Invalid URL"
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                errorMessage = "Invalid response"
                isLoading = false
                return
            }

            let decodedData = try JSONDecoder().decode(ExperienceDetails.self, from: data)
            self.experienceDetails = decodedData
            
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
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
