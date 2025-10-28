//
//  ExperienceDetails.swift
//  34ML
//
//  Created by Ashraf on 28/10/2025.
//

struct ExperienceDetails: Codable {
    let meta: Meta?
    let data: ExperienceData?
    let pagination: Pagination?
}

struct ExperienceData: Codable,Identifiable, Equatable {
    let id, title: String?
    let coverPhoto: String?
    let description: String?
    let viewsNo, recommended, hasVideo: Int?
    var likesNo: Int?
    let tourURL: String?
    let tourHTML: String?
    let tourXML: String?
    let famousFigure: String?
    let founded, detailedDescription, address: String?
    let gmapLocation: GmapLocation?
    let startingPrice: Int?
    let rating, reviewsNo: Int?
    let audioURL: String?
    let hasAudio: Bool?
    var isLiked: Bool? = false

    enum CodingKeys: String, CodingKey {
        case id, title
        case coverPhoto = "cover_photo"
        case description
        case viewsNo = "views_no"
        case likesNo = "likes_no"
        case recommended
        case hasVideo = "has_video"
        case tourURL = "tour_url"
        case tourHTML = "tour_html"
        case tourXML = "tour_xml"
        case famousFigure = "famous_figure"
        case founded
        case detailedDescription = "detailed_description"
        case address
        case gmapLocation = "gmap_location"
        case startingPrice = "starting_price"
        case rating
        case reviewsNo = "reviews_no"
        case audioURL = "audio_url"
        case hasAudio = "has_audio"
        case isLiked
    }
}
