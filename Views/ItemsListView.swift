//
//  ItemsListView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This view shows the main list of all 10 scavenger hunt clues.
//

import SwiftUI
import SwiftData

struct ItemsListView: View {
    // This view receives the HuntStore from ContentView to pass it down to detail views.
    let store: HuntStore
    
    // The @Query macro automatically fetches my HuntItems from SwiftData
    // and keeps the list updated when changes are made.
    // I added <HuntItem> to be explicit and fix the compiler error.
    @Query(sort: [SortDescriptor<HuntItem>(\.businessName)]) private var items: [HuntItem]

    // I'm creating my own init method here because the default one becomes private
    // when using private properties like @Query.
    // This init is accessible to ContentView and only takes the 'store' parameter.
    init(store: HuntStore) {
        self.store = store
    }

    var body: some View {
        List {
            Section("Your Clues") {
                ForEach(items) { item in
                    // Each item is a NavigationLink that goes to the detail view.
                    NavigationLink(value: item) {
                        HStack(spacing: 12) {
                            // Display the photo thumbnail if it exists, otherwise show a placeholder.
                            if let uiImage = item.photoImage {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 44, height: 44)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                placeholder
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.businessName).font(.headline)
                                Text(item.clue).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                            }
                            
                            Spacer()
                            
                            // Show a checkmark if the item has been found.
                            if item.isFound {
                                Image(systemName: "checkmark.seal.fill").foregroundColor(.green).imageScale(.large)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Scavenger Hunt")
        .navigationDestination(for: HuntItem.self) { item in
            ItemDetailView(store: store, item: item)
        }
    }
    
    // A reusable placeholder view for items without a photo.
    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8).fill(.thickMaterial)
            Image(systemName: "camera").imageScale(.large).foregroundStyle(.secondary)
        }.frame(width: 44, height: 44)
    }
}

// This preview block is necessary for the canvas to render the view correctly.
// It sets up an in-memory database just for the preview.
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: HuntItem.self, configurations: config)
    let store = HuntStore(context: container.mainContext)
    
    return NavigationStack {
        ItemsListView(store: store)
    }
    .modelContainer(container)
}

