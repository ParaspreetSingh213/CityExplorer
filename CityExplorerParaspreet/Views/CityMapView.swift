import SwiftUI
import MapKit

struct CityMapView: View {

    @Bindable var viewModel: CityExplorerViewModel

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            HStack {

                Label(
                    "Explore City",
                    systemImage: "map.fill"
                )
                .font(.headline)

                Spacer()

                Button("Reset Map") {

                    viewModel.resetMap()
                }
                .font(.subheadline)
            }

            HStack {

                TextField(
                    "Search parks, cafes, museums...",
                    text: $viewModel.searchText
                )
                .textFieldStyle(.roundedBorder)
                .submitLabel(.search)
                .onSubmit {

                    Task {
                        await viewModel.searchPlaces()
                    }
                }

                Button("Search") {

                    Task {
                        await viewModel.searchPlaces()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isSearching)
            }

            if viewModel.isSearching {

                ProgressView("Searching places...")
                    .frame(maxWidth: .infinity)
            }

            Map(
                position: $viewModel.cameraPosition,
                selection: $viewModel.selectedMarker
            ) {

                Annotation(
                    viewModel.selectedCity.name,
                    coordinate: viewModel.selectedCity.coordinate
                ) {

                    Image(systemName: "building.2.fill")
                        .foregroundStyle(.white)
                        .padding(9)
                        .background(Color.blue)
                        .clipShape(Circle())
                }

                ForEach(viewModel.searchResults) { place in

                    Marker(
                        place.name,
                        coordinate: place.coordinate
                    )
                    .tint(.red)
                    .tag(place.id)
                }

                if let route = viewModel.route {

                    MapPolyline(route.polyline)
                        .stroke(.blue, lineWidth: 6)
                }
            }
            .mapControls {

                MapCompass()

                MapScaleView()
            }
            .frame(height: 350)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .onChange(of: viewModel.selectedMarker) {

                viewModel.selectMarker()
            }

            if viewModel.isCalculatingRoute {

                ProgressView("Calculating route...")
                    .frame(maxWidth: .infinity)
                    .padding()
            }

            if let route = viewModel.route {

                VStack(alignment: .leading, spacing: 10) {

                    Text("Driving Directions")
                        .font(.headline)

                    Text(
                        "\(viewModel.selectedCity.name) → \(viewModel.routeDestination)"
                    )
                    .font(.subheadline)

                    Divider()

                    HStack {

                        Label(
                            "Distance",
                            systemImage: "road.lanes"
                        )

                        Spacer()

                        Text(
                            "\(route.distance / 1000, specifier: "%.2f") km"
                        )
                        .bold()
                    }

                    HStack {

                        Label(
                            "Estimated Time",
                            systemImage: "clock"
                        )

                        Spacer()

                        Text(
                            "\(route.expectedTravelTime / 60, specifier: "%.0f") min"
                        )
                        .bold()
                    }

                    Button(
                        "Clear Route",
                        role: .destructive
                    ) {

                        viewModel.clearRoute()
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .clipShape(
                    RoundedRectangle(cornerRadius: 10)
                )
            }

            if !viewModel.searchResults.isEmpty {

                Text(
                    "Search Results (\(viewModel.searchResults.count))"
                )
                .font(.headline)

                ForEach(viewModel.searchResults) { place in

                    Button {

                        viewModel.selectPlace(place)

                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(.red)
                                .font(.title2)

                            VStack(alignment: .leading, spacing: 5) {

                                Text(place.name)
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(.primary)

                                Text(place.address)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(
                            Color.gray.opacity(0.08)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 8)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .sheet(
            item: $viewModel.selectedPlace,
            onDismiss: {

                viewModel.selectedMarker = nil

            }
        ) { place in

            PlaceDetailView(
                place: place,
                viewModel: viewModel
            )
        }
    }
}
