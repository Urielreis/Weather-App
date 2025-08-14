//
//  ForecastModel.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import Foundation

// MARK: - Modelo para a previsão do tempo de 5 dias
struct ForecastResponse: Codable {
    let cod: String
    let message: Int
    let cnt: Int
    let list: [ForecastItem]
    let city: City
}

// MARK: - Informações da cidade
struct City: Codable {
    let id: Int
    let name: String
    let coord: Coordinates
    let country: String
    let population: Int
    let timezone: Int
    let sunrise: Int
    let sunset: Int
    
    // Horário do nascer do sol formatado
    var formattedSunrise: String {
        let date = Date(timeIntervalSince1970: Double(sunrise))
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    // Horário do pôr do sol formatado
    var formattedSunset: String {
        let date = Date(timeIntervalSince1970: Double(sunset))
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Item de previsão individual (para cada período de 3 horas)
struct ForecastItem: Codable, Identifiable {
    let dt: Int
    let main: Main
    let weather: [Weather]
    let clouds: Clouds
    let wind: Wind
    let visibility: Int
    let pop: Double
    let sys: ForecastSys
    let dtTxt: String
    let rain: Rain?
    
    var id: String { dtTxt }
    
    enum CodingKeys: String, CodingKey {
        case dt, main, weather, clouds, wind, visibility, pop, sys
        case dtTxt = "dt_txt"
        case rain
    }
    
    // Data formatada
    var formattedDate: String {
        let date = Date(timeIntervalSince1970: Double(dt))
        let formatter = DateFormatter()
        formatter.dateFormat = "E, d MMM"
        return formatter.string(from: date)
    }
    
    // Hora formatada
    var formattedTime: String {
        let date = Date(timeIntervalSince1970: Double(dt))
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    // Probabilidade de precipitação em porcentagem
    var precipitationProbability: String {
        return "\(Int(pop * 100))%"
    }
}

// MARK: - Sistema para previsão
struct ForecastSys: Codable {
    let pod: String
}

// MARK: - Dados de chuva
struct Rain: Codable {
    let threeHour: Double?
    
    enum CodingKeys: String, CodingKey {
        case threeHour = "3h"
    }
}