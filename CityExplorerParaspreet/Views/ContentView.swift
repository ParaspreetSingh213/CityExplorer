import SwiftUI

struct ContentView: View {

    @State private var viewModel = CityExplorerViewModel()

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 16) {

                    CitySelectionView(
                        viewModel: viewModel
                    )

                    CityWeatherView(
                        viewModel: viewModel
                    )

                    CityMapView(
                        viewModel: viewModel
                    )

                    Text("Weather data provided by Open-Meteo")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Maps and directions provided by Apple MapKit")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("City Explorer")
            .task(id: viewModel.selectedCity) {

                viewModel.changeCity()

                await viewModel.loadWeather()
            }
            .alert(
                "City Explorer",
                isPresented: $viewModel.showAlert
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(viewModel.alertMessage)
            }
        }
    }
}

#Preview {
    ContentView()
}
