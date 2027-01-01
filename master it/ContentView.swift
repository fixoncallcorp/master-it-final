//
//  ContentView.swift
//  master it
//
//  Created by acot on 7/6/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Item.timestamp, ascending: true)],
        animation: .default)
    private var items: FetchedResults<Item>
    @State private var saveFailed = false

    var body: some View {
        NavigationView {
            List {
                ForEach(items) { item in
                    NavigationLink {
                        if let timestamp = item.timestamp {
                            Text("Item at \(timestamp, formatter: itemFormatter)")
                        } else {
                            Text("Unknown timestamp")
                        }
                    } label: {
                        if let timestamp = item.timestamp {
                            Text(timestamp, formatter: itemFormatter)
                        } else {
                            Text("Unknown timestamp")
                        }
                    }
                    .accessibilityIdentifier("timestamp-row")
                }
                .onDelete(perform: deleteItems)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                    .accessibilityIdentifier("add-item")
                }
            }
            Text("Select an item")
        }
        .alert("Could not save changes", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes were not saved. Please try again.")
        }
    }

    private func addItem() {
        withAnimation {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()

            do {
                try PersistenceController.saveOrRollback(viewContext)
            } catch {
                saveFailed = true
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { items[$0] }.forEach(viewContext.delete)

            do {
                try PersistenceController.saveOrRollback(viewContext)
            } catch {
                saveFailed = true
            }
        }
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
