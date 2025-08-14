//
//  LocationService.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import Foundation
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject {
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    @Published var location: CLLocation?
    @Published var status: CLAuthorizationStatus?
    @Published var placemark: CLPlacemark?
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    // Singleton para acesso global
    static let shared = LocationService()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startUpdatingLocation() {
        isLoading = true
        locationManager.startUpdatingLocation()
    }
    
    func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }
    
    func getPlacemark(for location: CLLocation) {
        isLoading = true
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                self?.placemark = placemarks?.first
            }
        }
    }
    
    func getLocation(for address: String) {
        isLoading = true
        geocoder.geocodeAddressString(address) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                if let location = placemarks?.first?.location {
                    self?.location = location
                    self?.placemark = placemarks?.first
                }
            }
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        status = manager.authorizationStatus
        
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            startUpdatingLocation()
        case .denied, .restricted:
            errorMessage = "Permissão de localização negada. Por favor, habilite nas configurações."
            isLoading = false
        case .notDetermined:
            // Aguardando resposta do usuário
            break
        @unknown default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // Atualiza a localização apenas se for significativamente diferente
        if self.location == nil || self.location!.distance(from: location) > 500 {
            self.location = location
            getPlacemark(for: location)
        }
        
        isLoading = false
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
        errorMessage = error.localizedDescription
    }
}