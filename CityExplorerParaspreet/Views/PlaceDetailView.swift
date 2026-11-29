import SwiftUI

struct PlaceDetailView: View {

    let place: Place

    @Bindable var viewModel: CityExplorerViewModel

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        NavigationStack {

            VStack(alignment: .leading, spacing: 20) {

                HStack(spacing: 15) {

                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 45))
                        .foregroundStyle(.red)

                    Text(place.name)
                        .font(.title2)
                        .bold()
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {

                    Label(
                        "Address",
                        systemImage: "location"
                    )
                    .font(.headline)

                    Text(place.address)
                        .foregroundStyle(.secondary)
                }

                Divider()

                Text("Coordinates")
                    .font(.headline)

                Text("Latitude: \(place.latitude, specifier: "%.4f")")

                Text("Longitude: \(place.longitude, specifier: "%.4f")")

                Divider()

                Button {

                    Task {
                        await viewModel.getDirections(to: place)
                    }

                } label: {

                    Label(
                        "Get Directions",
                        systemImage: "car.fill"
                    )
                    .frame(maxWidth: .infinity)
                    .padding(5)
                }
                .buttonStyle(.borderedProminent)

                Spacer()
            }
            .padding(20)
            .navigationTitle("Place Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .confirmationAction) {

                    Button("Done") {

                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
