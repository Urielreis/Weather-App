//
//  WeatherViewModel.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import Foundation
import CoreLocation
import Combine

class WeatherViewModel: ObservableObject {
    // Serviços
    private let weatherService = WeatherService.shared
    private let locationService = LocationService.shared
    
    // Dados meteorológicos
    @Published var currentWeather: WeatherResponse?
    @Published var forecast: ForecastResponse?
    
    // Estado da UI
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedCity: String?
    
    // Dados agrupados por dia para a previsão
    @Published var dailyForecasts: [String: [ForecastItem]] = [:]
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupSubscriptions()
    }
    
    private func setupSubscriptions() {
        // Observa mudanças na localização
        locationService.$location
            .compactMap { $0 }
            .sink { [weak self] location in
                self?.fetchWeatherForLocation(location)
            }
            .store(in: &cancellables)
        
        // Observa erros de localização
        locationService.$errorMessage
            .compactMap { $0 }
            .assign(to: &$errorMessage)
    }
    
    // MARK: - Ações públicas
    
    func requestLocationPermission() {
        locationService.requestPermission()
    }
    
    func refreshWeather() {
        if let location = locationService.location {
            fetchWeatherForLocation(location)
        } else {
            let city = selectedCity ?? searchText
            if !city.isEmpty {
                fetchWeatherForCity(city)
            }
        }
    }
    
    func searchCity() {
        guard !searchText.isEmpty else { return }
        fetchWeatherForCity(searchText)
    }
    
    // MARK: - Métodos privados
    
    private func fetchWeatherForLocation(_ location: CLLocation) {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Busca clima atual
                let weather = try await weatherService.getCurrentWeather(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude
                )
                
                // Busca previsão
                let forecast = try await weatherService.getForecast(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude
                )
                
                await MainActor.run {
                    self.currentWeather = weather
                    self.forecast = forecast
                    self.processForecastData(forecast)
                    self.selectedCity = weather.name
                    self.isLoading = false
                }
            } catch let error as WeatherError {
                await MainActor.run {
                    self.errorMessage = error.message
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    private func fetchWeatherForCity(_ city: String) {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Busca clima atual
                let weather = try await weatherService.getCurrentWeather(city: city)
                
                // Busca previsão
                let forecast = try await weatherService.getForecast(city: city)
                
                await MainActor.run {
                    self.currentWeather = weather
                    self.forecast = forecast
                    self.processForecastData(forecast)
                    self.selectedCity = weather.name
                    self.isLoading = false
                }
            } catch let error as WeatherError {
                await MainActor.run {
                    self.errorMessage = error.message
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    // Processa os dados de previsão para agrupar por dia
    private func processForecastData(_ forecast: ForecastResponse) {
        var groupedForecasts: [String: [ForecastItem]] = [:]
        
        for item in forecast.list {
            let date = Date(timeIntervalSince1970: Double(item.dt))
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let dateKey = formatter.string(from: date)
            
            if groupedForecasts[dateKey] == nil {
                groupedForecasts[dateKey] = []
            }
            
            groupedForecasts[dateKey]?.append(item)
        }
        
        self.dailyForecasts = groupedForecasts
    }
    
    // MARK: - Formatadores e Helpers
    
    // Retorna a data atual formatada
    var currentDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: Date()).capitalized
    }
    
    // Retorna a hora atual formatada
    var currentTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }
    
    // Retorna a temperatura atual formatada
    var currentTemperature: String {
        guard let temp = currentWeather?.main.temp else { return "--" }
        return String(format: "%.1f°C", temp)
    }
    
    // Retorna a condição meteorológica atual
    var currentCondition: String {
        guard let condition = currentWeather?.weather.first?.description else { return "--" }
        return condition.capitalized
    }
    
    // Retorna a URL do ícone da condição atual
    var currentIconURL: URL? {
        guard let icon = currentWeather?.weather.first?.icon else { return nil }
        return URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")
    }
    
    // Retorna a sensação térmica formatada
    var feelsLike: String {
        guard let feelsLike = currentWeather?.main.feelsLike else { return "--" }
        return String(format: "%.1f°C", feelsLike)
    }
    
    // Retorna a umidade formatada
    var humidity: String {
        guard let humidity = currentWeather?.main.humidity else { return "--" }
        return "\(humidity)%"
    }
    
    // Retorna a velocidade do vento formatada
    var windSpeed: String {
        guard let speed = currentWeather?.wind.speed else { return "--" }
        return String(format: "%.1f km/h", speed * 3.6) // Converte m/s para km/h
    }
    
    // Retorna a direção do vento
    var windDirection: String {
        guard let direction = currentWeather?.wind.direction else { return "--" }
        return direction
    }
    
    // Retorna a visibilidade formatada
    var visibility: String {
        guard let visibility = currentWeather?.visibility else { return "--" }
        return "\(visibility / 1000) km" // Converte metros para quilômetros
    }
    
    // Retorna o horário do nascer do sol formatado
    var sunrise: String {
        guard let _ = currentWeather?.sys.sunrise,
              let timezone = currentWeather?.timezone else { return "--" }
        return currentWeather?.sys.formattedSunrise(timezone: timezone) ?? "--"
    }
    
    // Retorna o horário do pôr do sol formatado
    var sunset: String {
        guard let _ = currentWeather?.sys.sunset,
              let timezone = currentWeather?.timezone else { return "--" }
        return currentWeather?.sys.formattedSunset(timezone: timezone) ?? "--"
    }
}
