import Foundation

class WeatherService {

    func fetchWeather(for city: City) async throws -> WeatherResponse {

        var components = URLComponents(
            string: "https://api.open-meteo.com/v1/forecast"
        )

        components?.queryItems = [
            URLQueryItem(
                name: "latitude",
                value: String(city.latitude)
            ),
            URLQueryItem(
                name: "longitude",
                value: String(city.longitude)
            ),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,weather_code"
            ),
            URLQueryItem(
                name: "daily",
                value: "temperature_2m_max,temperature_2m_min,weather_code"
            ),
            URLQueryItem(
                name: "forecast_days",
                value: "5"
            ),
            URLQueryItem(
                name: "timezone",
                value: "auto"
            )
        ]

        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()

        return try decoder.decode(
            WeatherResponse.self,
            from: data
        )
    }
}
