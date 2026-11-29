import SwiftUI

struct ForecastView: View {

    let cityName: String
    let forecastDays: [ForecastDay]

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        NavigationStack {

            List(forecastDays) { day in

                HStack(spacing: 15) {

                    Image(systemName: day.icon)
                        .font(.system(size: 28))
                        .foregroundStyle(.orange)
                        .frame(width: 45)

                    VStack(alignment: .leading, spacing: 5) {

                        Text(day.date)
                            .font(.headline)

                        Text(day.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 5) {

                        if let maximum = day.maximumTemperature {

                            Text("High: \(maximum, specifier: "%.1f")°C")
                                .foregroundStyle(.red)

                        } else {
                            Text("High: N/A")
                        }

                        if let minimum = day.minimumTemperature {

                            Text("Low: \(minimum, specifier: "%.1f")°C")
                                .foregroundStyle(.blue)

                        } else {
                            Text("Low: N/A")
                        }
                    }
                    .font(.subheadline)
                }
                .padding(.vertical, 8)
            }
            .navigationTitle("\(cityName) Forecast")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .confirmationAction) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
