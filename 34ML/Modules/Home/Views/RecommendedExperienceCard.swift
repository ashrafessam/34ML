//
//  RecommendedExperienceCard.swift
//  34ML
//
//  Created by Ashraf on 26/10/2025.
//

import SwiftUI
import Kingfisher

struct RecommendedExperienceCard: View {
    
    let experience: Datum
    var showRecommendedBadge: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                if let urlString = experience.coverPhoto, let url = URL(string: urlString) {
                    KFImage(url)
                        .resizable()
                        .placeholder {
                            Color.gray.opacity(0.3)
                        }
                        .cacheOriginalImage()
                        .scaledToFill()
                        .frame(width: UIScreen.main.bounds.width * 0.9, height: 180)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    Color.gray.opacity(0.3)
                        .frame(width: UIScreen.main.bounds.width * 0.9, height: 180)
                        .cornerRadius(12)
                }
                
                Button(action: {
                    print("Info tapped")
                }) {
                    Image("info-button")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                        .padding(8)
                        .clipShape(Circle())
                }
                .frame(width: 25, height: 25)
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                
                Image("360")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .position(
                        x: UIScreen.main.bounds.width * 0.9 / 2,
                        y: 180 / 2
                    )
                
                
                if showRecommendedBadge {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 12))
                        Text("RECOMMENDED")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.6))
                    .clipShape(Capsule())
                    .padding(10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                
                HStack(spacing: 4) {
                    Image("eye")
                        .foregroundColor(.white)
                    Text("\(experience.viewsNo ?? 0)")
                        .foregroundColor(.white)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Spacer()
                    Image("pictures")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .padding(.trailing, 10)
                }
                .padding(8)
                .cornerRadius(12)
                .padding([.leading, .bottom], 5)
            }
            
            
            
            HStack {
                Text("\(experience.title ?? "")")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Label("\(experience.likesNo ?? 0)", systemImage: "heart.fill")
                    .font(.subheadline)
                    .foregroundColor(.orange)
            }
            .padding(.horizontal, 8)
        }
        .frame(width: UIScreen.main.bounds.width * 0.9)
        .background(Color.white)
        .cornerRadius(16)
    }
}

#Preview {
    RecommendedExperienceCard(
        experience: Datum(
            id: "1",
            title: "Nubian House",
            description: "Description",
            coverPhoto: "https://example.com/sample1.jpg",
            viewsNo: 156,
            likesNo: 372,
            gmapLocation: GmapLocation(type: "", coordinates: [1.0])
        )
    )
}

