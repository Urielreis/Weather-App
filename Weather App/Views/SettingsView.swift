//
//  SettingsView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI
import UserNotifications

struct SettingsView: View {
    @AppStorage("temperatureUnit") private var temperatureUnit = "celsius"
    @AppStorage("windSpeedUnit") private var windSpeedUnit = "kmh"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Unidades")) {
                    Picker("Temperatura", selection: $temperatureUnit) {
                        Text("Celsius (°C)").tag("celsius")
                        Text("Fahrenheit (°F)").tag("fahrenheit")
                    }
                    
                    Picker("Velocidade do Vento", selection: $windSpeedUnit) {
                        Text("km/h").tag("kmh")
                        Text("m/s").tag("ms")
                        Text("mph").tag("mph")
                    }
                }
                
                Section(header: Text("Notificações")) {
                    Toggle("Alertas de Clima", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { newValue in
                            if newValue {
                                // Solicitar permissão para notificações
                                requestNotificationPermission()
                            }
                        }
                    
                    if notificationsEnabled {
                        Text("Você receberá alertas sobre mudanças significativas no clima.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("Sobre")) {
                    HStack {
                        Text("Versão")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Dados fornecidos por")
                        Spacer()
                        Text("OpenWeatherMap")
                            .foregroundColor(.blue)
                    }
                }
                
                Section {
                    Link(destination: URL(string: "https://openweathermap.org/")!) {
                        HStack {
                            Text("Visite OpenWeatherMap")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                    }
                    
                    Link(destination: URL(string: "https://openweathermap.org/terms")!) {
                        HStack {
                            Text("Termos de Serviço")
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                    }
                }
            }
            .navigationTitle("Configurações")
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if let error = error {
                print("Erro ao solicitar permissão para notificações: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    SettingsView()
}