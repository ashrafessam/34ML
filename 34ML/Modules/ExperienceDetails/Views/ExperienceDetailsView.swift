//
//  ExperienceDetailsView.swift
//  34ML
//
//  Created by Ashraf on 26/10/2025.
//

import SwiftUI
import CoreLocation
import Kingfisher

struct ExperienceDetailsView: View {
    
    @StateObject private var viewModel = ExperienceDetailViewModel()
    @Binding var experience: Datum
    
    @State private var locationName: String = "Loading..."
    @State private var isLiked: Bool = false
    
    let experienceId: String
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                
                GeometryReader { geo in
                    let width = geo.size.width
                    let height = width * (10.0 / 16.0)
                    
                    ZStack {
                        KFImage(URL(string: experience.coverPhoto ?? ""))
                            .placeholder {
                                Color.gray.opacity(0.3)
                            }
                            .setProcessor(DownsamplingImageProcessor(size: CGSize(width: width, height: height)))
                            .fade(duration: 0.3)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: height)
                            .clipped()
                            .background(Color.gray.opacity(0.3))
                            .position(x: geo.size.width / 2, y: height / 2) // centers it correctly
                            .ignoresSafeArea(edges: .top) // pushes image to top edge
                        
                        Button(action: {
                            // Explore action
                        }) {
                            Text("EXPLORE NOW")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.orange)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 16)
                                .background(Color.white)
                                .cornerRadius(6)
                        }
                        .frame(width: width, height: height, alignment: .center)
                        
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: "eye.fill")
                                Text("\(experience.viewsNo ?? 0) views")
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image("pictures")
                                .font(.body)
                                .foregroundColor(.white)
                        }
                        .padding(12)
                        .frame(width: width, height: height, alignment: .bottom)
                    }
                    .frame(width: width, height: height)
                }
                .frame(height: UIScreen.main.bounds.width * (10.0 / 16.0))
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(experience.title ?? "Unknown")
                                .font(.title3.weight(.bold))
                            Text(locationName)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        
                        HStack(spacing: 5) {
                            Button(action: {
                                guard !isLiked else { return }
                                viewModel.likeExperience(experienceId: experienceId) { updatedLikes in
                                    DispatchQueue.main.async {
                                        if let updatedLikes = updatedLikes {
                                            experience.likesNo = updatedLikes
                                            experience.isLiked = true
                                            isLiked = true
                                        }
                                    }
                                }
                            }) {
                                Image(isLiked ? "liked-button" : "like-button")
                                    .font(.title2)
                                    .foregroundColor(.red)
                            }
                            .disabled(isLiked)
                            
                            Text("\(experience.likesNo ?? 0)")
                                .font(.subheadline)
                                .foregroundColor(.black)
                        }
                    }
                }
                
                Divider()
                    .background(Color.gray.opacity(0.5))
                    .padding(.top, 8)
                    .padding(.bottom, 8)
                    .padding(.horizontal, 20)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description")
                        .font(.title2.weight(.bold))
                    
                    Text(experience.description ?? "No Description Available")
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineSpacing(5)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .edgesIgnoringSafeArea(.top)
        .onAppear {
            Task {
                await viewModel.fetchExperience(by: experienceId)
                
                if let cached = LocationCacheManager.shared.getLocation(for: experience.id) {
                    locationName = cached
                    print("Loaded cached location for \(experience.id): \(cached)")
                } else if let coords = experience.gmapLocation?.coordinates, coords.count >= 2 {
                    let longitude = coords[0]
                    let latitude = coords[1]
                    
                    getLocationName(latitude: latitude, longitude: longitude) { name in
                        DispatchQueue.main.async {
                            let result = name ?? "Unknown Location"
                            locationName = result
                            
                            LocationCacheManager.shared.saveLocation(for: experience.id, name: result)
                            print("Saved location for \(experience.id): \(result)")
                        }
                    }
                } else {
                    locationName = "Unknown Location"
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var mockExperience = Datum(
        id: "7f209d18-36a1-44d5-a0ed-b7eddfad48d6",
        title: "Nubian House",
        description: "Beautiful place by the Nile",
        coverPhoto: "https://example.com/sample1.jpg",
        viewsNo: 156,
        likesNo: 372,
        gmapLocation: GmapLocation(type: "", coordinates: [31.2, 30.0])
    )
    
    ExperienceDetailsView(
        experience: $mockExperience,
        experienceId: mockExperience.id
    )
}
