//
//  HomeView.swift
//  34ML
//
//  Created by Ashraf on 26/10/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var searchText = ""
    
    @State private var selectedCardIndex: Int? = nil
    @State private var selectedSection: ExperienceSection? = nil
    
    enum ExperienceSection {
        case recommended
        case mostRecent
        case search
    }
    
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Button(action: {}) {
                    Image(systemName: "line.horizontal.3")
                        .font(.title3)
                        .foregroundColor(.primary)
                }
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .onChange(of: searchText) { newValue in
                            Task {
                                await viewModel.searchExperiences(query: newValue)
                            }
                        }
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                
                Button(action: {}) {
                    Image(systemName: "bell")
                        .font(.title3)
                        .foregroundColor(.primary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome!")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Now you can explore any experience in 360 degrees and get all the details about it all in one place.")
                    .font(.subheadline)
                    .bold()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 15) {
                    
                    
                    if !searchText.isEmpty {
                        if viewModel.isLoading {
                            ProgressView()
                                .padding()
                        } else if let error = viewModel.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .padding()
                        } else if viewModel.searchResults.isEmpty {
                            Text("No results found.")
                                .foregroundColor(.gray)
                                .padding()
                        } else {
                            ForEach(Array(viewModel.searchResults.enumerated()), id: \.element.id) { index, experience in
                                RecommendedExperienceCard(experience: experience, showRecommendedBadge: false)
                                    .onTapGesture {
                                        selectedCardIndex = index
                                        selectedSection = .search
                                    }
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        
                        Text("Recommended Experiences")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .frame(height: 150)
                                } else if let error = viewModel.errorMessage {
                                    Text(error)
                                        .foregroundColor(.red)
                                } else {
                                    ForEach(Array(viewModel.recommendedExperiences.enumerated()), id: \.element.id) { index, experience in
                                        RecommendedExperienceCard(experience: experience, showRecommendedBadge: true)
                                            .onTapGesture {
                                                selectedCardIndex = index
                                                selectedSection = .recommended
                                            }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        Text("Most Recent")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 16) {
                            if viewModel.isLoading {
                                ProgressView()
                            } else if let error = viewModel.errorMessage {
                                Text(error)
                                    .foregroundColor(.red)
                            } else {
                                ForEach(Array(viewModel.mostRecentExperiences.enumerated()), id: \.element.id) { index, experience in
                                    RecommendedExperienceCard(experience: experience, showRecommendedBadge: false)
                                        .onTapGesture {
                                            selectedCardIndex = index
                                            selectedSection = .mostRecent
                                        }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: Binding(
            get: { selectedCardIndex != nil && selectedSection != nil },
            set: { if !$0 { selectedCardIndex = nil; selectedSection = nil } }
        )) {
            if let index = selectedCardIndex, let section = selectedSection {
                switch section {
                case .recommended:
                    ExperienceDetailsView(experience: $viewModel.recommendedExperiences[index], experienceId: $viewModel.recommendedExperiences[index].id)
                        .presentationDetents([.large])
                case .mostRecent:
                    ExperienceDetailsView(experience: $viewModel.mostRecentExperiences[index], experienceId: $viewModel.mostRecentExperiences[index].id)
                        .presentationDetents([.large])
                case .search:
                    ExperienceDetailsView(experience: $viewModel.searchResults[index], experienceId: $viewModel.searchResults[index].id)
                                            .presentationDetents([.large])
                }
            }
        }
        .onAppear {
            Task {
                await viewModel.loadData()
            }
        }
    }
}

#Preview {
    HomeView()
}
