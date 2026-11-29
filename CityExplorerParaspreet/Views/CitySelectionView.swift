import SwiftUI

struct CitySelectionView: View {

    @Bindable var viewModel: CityExplorerViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Select a City")
                .font(.headline)

            Picker("City", selection: $viewModel.selectedCity) {
                ForEach(City.cities) { city in
                    Text(city.name)
                        .tag(city)
                }
            }
            .pickerStyle(.segmented)

            Divider()

            Text(viewModel.selectedCity.name)
                .font(.title2)
                .bold()

            Text("Latitude: \(viewModel.selectedCity.latitude, specifier: "%.4f")")

            Text("Longitude: \(viewModel.selectedCity.longitude, specifier: "%.4f")")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
