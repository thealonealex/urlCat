//Thanks to Leo (cheetahbyte) for the EditableList code!

import SwiftUI

struct EditableList<ID: Hashable, Row: View>: View {
    let ids: [ID]
    @Binding var selection: ID?
    var emptyMessage = "No items added yet"
    let onAdd: () -> Void
    let onEdit: (ID) -> Void
    let onRemove: (ID) -> Void
    @ViewBuilder let row: (ID) -> Row
    
    var body: some View {
        let border = RoundedRectangle(cornerRadius: 6, style: .continuous)
        let selected = selection.flatMap { ids.contains($0) ? $0 : nil }
        
        VStack(spacing: 0) {
            List(ids, id: \.self, selection: $selection, rowContent: row)
                .listStyle(.inset)
                .frame(height: 140)
                .overlay {
                    if ids.isEmpty {
                        Text(emptyMessage)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .allowsHitTesting(false)
                    }
                }
                .contextMenu(forSelectionType: ID.self) { items in
                    if let id = items.first {
                        Button("Edit") { onEdit(id) }
                        Button("Delete", role: .destructive) { onRemove(id) }
                    }
                } primaryAction: { items in
                    if let id = items.first { onEdit(id) }
                }
                .onDeleteCommand { if let selected { onRemove(selected) } }
            
            Divider()
            HStack(spacing: 0) {
                button("Add", "plus", action: onAdd)
                Divider()
                button("Delete", "minus") { if let selected { onRemove(selected) } }
                    .disabled(selected == nil)
                Divider()
                button("Edit", "pencil") { if let selected { onEdit(selected) } }
                    .disabled(selected == nil)
                Spacer()
            }
            .frame(height: 20)
            .buttonStyle(.borderless)
            .background(Color(nsColor: .controlBackgroundColor))
        }
        .clipShape(border)
        .overlay(border.stroke(Color(nsColor: .separatorColor)))
    }
    
    private func button(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .frame(width: 24, height: 20)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(title)
        .help(title)
    }
}
