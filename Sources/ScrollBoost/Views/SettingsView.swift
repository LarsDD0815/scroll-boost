// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 Lars Scherr

import ScrollBoostCore
import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: AppModel
    var showAbout: () -> Void
    @State private var selection: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !model.trusted {
                PermissionNotice()
                Divider()
            }

            Card { FactorRow(title: "All apps", factor: $model.settings.globalFactor) }

            Text("Per-app speed")
                .font(.caption).foregroundStyle(.secondary)
                .padding(.leading, 12)
                .padding(.bottom, -6)

            appList

            Card {
                SwitchRow(title: "Enable Scroll Boost", isOn: $model.settings.enabled)
                Divider().padding(.horizontal, 12)
                SwitchRow(title: "Launch at login",
                          isOn: Binding(get: { model.loginItem }, set: { model.setLoginItem($0) }))
                Divider().padding(.horizontal, 12)
                SwitchRow(title: "Show in menu bar",
                          isOn: Binding(get: { !model.settings.hideIcon },
                                        set: { model.settings.hideIcon = !$0 }))
            }

            if model.settings.hideIcon {
                Text("The app keeps running in the background. To open the settings, just launch Scroll Boost again.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let error = model.loginError {
                Text(error).font(.caption).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
            }

            Divider()

            footer
        }
        .padding(16)
        .frame(width: 380)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("Scroll Boost \(appVersion)").font(.caption.weight(.semibold))
                Button("About & Help", action: showAbout)
                    .buttonStyle(.link)
                    .font(.caption)
            }
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
        }
    }

    // App list with +/− below, as in System Settings.
    private var appList: some View {
        Card {
            ForEach($model.settings.rules) { $rule in
                let id = rule.id
                FactorRow(title: rule.name, factor: $rule.factor)
                    .contentShape(Rectangle())
                    .background(selection == id ? Color.accentColor.opacity(0.22) : Color.clear)
                    .onTapGesture { selection = selection == id ? nil : id }
                    .contextMenu { Button("Remove") { remove(id) } }

                Divider().padding(.horizontal, 12)
            }

            HStack(spacing: 4) {
                addMenu

                Divider().frame(height: 14)

                Button {
                    if let selection { remove(selection) }
                } label: {
                    Image(systemName: "minus").frame(width: 22, height: 20).contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .disabled(selection == nil)
                .help(selection == nil ? "Click an app first to remove it" : "Remove selected app")
                .accessibilityLabel("Remove selected app")

                Spacer()
            }
            .padding(.horizontal, 8)
            .frame(height: 30)
        }
    }

    private var addMenu: some View {
        Menu {
            ForEach(runningApps(), id: \.id) { app in
                Button(app.name) { model.settings.addRule(id: app.id, name: app.name) }
            }
            Divider()
            Button("Choose another app…") { model.chooseApp() }
        } label: {
            Image(systemName: "plus").frame(width: 22, height: 20)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Add app")
        .accessibilityLabel("Add app")
    }

    private func remove(_ id: String) {
        model.settings.removeRule(id: id)
        if selection == id { selection = nil }
    }

    /// Running apps that do not have a rule yet.
    private func runningApps() -> [(id: String, name: String)] {
        NSWorkspace.shared.runningApplications
            .compactMap { app -> (id: String, name: String)? in
                guard app.activationPolicy == .regular, let id = app.bundleIdentifier,
                      !model.settings.rules.contains(where: { $0.id == id }) else { return nil }
                return (id, app.localizedName ?? id)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
