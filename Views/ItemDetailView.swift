//
//  ItemDetailView.swift
//  iOSApp2
//
//  Created by Gurinder Saini on 2025-10-14
//
//  This view shows the details for one specific clue and allows the user to
//  take a photo to mark it as "found".
//

import SwiftUI

struct ItemDetailView: View {
    let store: HuntStore
    
    // Using @State here allows me to modify this specific item in this view.
    @State var item: HuntItem
    
    @State private var showCamera = false
    @State private var showClearConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(item.businessName).font(.largeTitle.bold())
                Text(item.clue).font(.title3).foregroundStyle(.secondary)

                if let image = item.photoImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    // Placeholder for when no photo has been taken yet.
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .frame(height: 220)
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: "camera.fill").font(.largeTitle)
                                Text("Take a picture when you find it!")
                            }.foregroundStyle(.secondary)
                        }
                }

                HStack {
                    Button(item.isFound ? "Retake Photo" : "I Found It – Take Photo") {
                        showCamera = true
                    }
                    .buttonStyle(.borderedProminent)

                    if item.isFound {
                        Button("Clear") { showClearConfirm = true }.buttonStyle(.bordered)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Clue Details")
        .navigationBarTitleDisplayMode(.inline)
        // This presents the ImagePicker as a sheet when the button is tapped.
        .sheet(isPresented: $showCamera) {
            ImagePicker { image in
                store.markFound(item, with: image)
            }
        }
        // An alert to confirm before deleting a photo.
        .alert("Remove this photo?", isPresented: $showClearConfirm) {
            Button("Remove", role: .destructive) { store.clearPhoto(item) }
        }
    }
}
