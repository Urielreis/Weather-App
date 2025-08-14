//
//  MainTabView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var weatherViewModel = WeatherViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Tela principal com clima atual
            CurrentWeatherView(viewModel: weatherViewModel)
                .tabItem {
                    Label("Clima", systemImage: "cloud.sun.fill")
                }
                .tag(0)
            
            // Tela de pesquisa
            SearchView(viewModel: weatherViewModel)
                .tabItem {
                    Label("Buscar", systemImage: "magnifyingglass")
                }
                .tag(1)
            
            // Tela de configurações
            SettingsView()
                .tabItem {
                    Label("Configurações", systemImage: "gear")
                }
                .tag(2)
        }
        .accentColor(.blue)
    }
}

#Preview {
    MainTabView()
}