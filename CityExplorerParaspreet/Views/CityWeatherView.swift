import SwiftUI

struct CityWeatherView: View {

    @Bindable var viewModel: CityExplorerViewModel

    @State private var showForecast = false

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text("Current Weather")
                .font(.headline)

            if viewModel.isLoadingWeather {

                ProgressView("Loading weather...")
                    .frame(maxWidth: .infinity)
                    .padding()

            } else if let weather = viewModel.currentWeather {

                HStack(spacing: 20) {

                    Image(systemName: weatherIcon(weather.weather_code))
                        .font(.system(size: 48))
                        .foregroundStyle(.orange)

                    VStack(alignment: .leading, spacing: 5) {

                        if let temperature = weather.temperature_2m {

                            Text("\(temperature, specifier: "%.1f")°C")
                                .font(.largeTitle)
                                .bold()

                        } else {
                            Text("Temperature unavailable")
                        }

                        Text(weatherDescription(weather.weather_code))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }

                Divider()

                HStack {
                    Label(
                        "Humidity",
                        systemImage: "humidity.fill"
                    )

                    Spacer()

                    if let humidity = weather.relative_humidity_2m {

                        Text("\(humidity, specifier: "%.0f")%")

                    } else {
                        Text("Unavailable")
                    }
                }

            } else {

                Text("Weather information unavailable.")
                    .foregroundStyle(.secondary)
            }

            Button {

                showForecast = true

            } label: {

                Label(
                    "View Forecast",
                    systemImage: "calendar"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(
                viewModel.forecastDays.isEmpty ||
                viewModel.isLoadingWeather
            )

            Button {

                Task {
                    await viewModel.loadWeather()
                }

            } label: {

                Label(
                    "Refresh Weather",
                    systemImage: "arrow.clockwise"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(viewModel.isLoadingWeather)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .sheet(isPresented: $showForecast) {

            ForecastView(
                cityName: viewModel.selectedCity.name,
                forecastDays: viewModel.forecastDays
            )
        }
    }
}
