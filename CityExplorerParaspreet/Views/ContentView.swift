import SwiftUI

struct ContentView: View {

    @State private var viewModel = CityExplorerViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {

                    CitySelectionView(viewModel: viewModel)

                }
                .padding()
            }
            .navigationTitle("City Explorer")
            .onChange(of: viewModel.selectedCity) {
                viewModel.changeCity()
            }
        }
    }
}

#Preview {
    ContentView()
}
