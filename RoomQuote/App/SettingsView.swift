//
//  SettingsView.swift
//  RoomQuote
//

import SwiftUI

struct SettingsView: View {
    @Environment(StoreManager.self) private var storeManager
    @Environment(MeasurementSystemManager.self) private var measurementManager
    @State private var showPaywall = false
    @State private var showRestoreAlert = false

    var body: some View {
        ZStack {
            Color.warmPlasterBg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    measurementCard
                    proCard
                    linksCard
                    aboutCard
                }
                .padding(20)
            }
        }
        .navigationTitle(String(localized: "Settings", comment: "Settings screen title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.warmPlasterBg, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .preferredColorScheme(.light)
        .sheet(isPresented: $showPaywall) {
            ProPaywallView()
        }
        .alert(String(localized: "Restore Purchases", comment: "Alert title"), isPresented: $showRestoreAlert) {
            Button(String(localized: "OK", comment: "Dismiss alert"), role: .cancel) {
                storeManager.restoreMessage = nil
                storeManager.errorMessage = nil
            }
        } message: {
            Text(storeManager.restoreMessage ?? storeManager.errorMessage ?? "")
        }
    }

    private var measurementCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "Units", comment: "Settings section"))
                .font(.headline)
                .foregroundStyle(Color.charcoalText)
            Text(String(localized: "Storage and calculations stay metric. Only display and packaging presets switch.", comment: "Units help"))
                .font(.footnote)
                .foregroundStyle(Color.concreteText)

            Picker(
                String(localized: "Measurement System", comment: "Units picker"),
                selection: Binding(
                    get: { measurementManager.preference },
                    set: { measurementManager.preference = $0 }
                )
            ) {
                ForEach(MeasurementPreference.allCases) { preference in
                    Text(preference.title).tag(preference)
                }
            }
            .pickerStyle(.segmented)

            HStack(spacing: 8) {
                Image(systemName: measurementManager.resolvedSystem == .metric ? "ruler" : "ruler.fill")
                    .foregroundStyle(Color.forestPrimary)
                Text(activeSystemCaption)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Color.concreteText)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .roomQuoteCard()
    }

    private var activeSystemCaption: String {
        switch measurementManager.resolvedSystem {
        case .metric:
            String(localized: "Active: Metric · m² / L / mm", comment: "Active unit system")
        case .imperial:
            String(localized: "Active: Imperial · sq ft / Gal / in", comment: "Active unit system")
        }
    }

    private var proCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        storeManager.isProUnlocked
                        ? String(localized: "RoomQuote Pro Unlocked", comment: "Pro status")
                        : String(localized: "Upgrade to RoomQuote Pro", comment: "Pro status")
                    )
                    .font(.headline)
                    .foregroundStyle(Color.charcoalText)
                    Text(
                        storeManager.isProUnlocked
                        ? String(localized: "Lifetime unlock is active. Restore anytime on your other devices.", comment: "Pro subtitle")
                        : String(localized: "One-time purchase · Lifetime unlock · No subscription", comment: "Pro subtitle")
                    )
                    .font(.footnote)
                    .foregroundStyle(Color.concreteText)
                }
                Spacer()
                Image(systemName: storeManager.isProUnlocked ? "checkmark.seal.fill" : "lock.open.fill")
                    .font(.title3)
                    .foregroundStyle(storeManager.isProUnlocked ? Color.arMintHighlight : Color.terracottaAccent)
            }

            if storeManager.isProUnlocked {
                Button {
                    Task {
                        await storeManager.restorePurchases()
                        showRestoreAlert = true
                    }
                } label: {
                    Label(String(localized: "Restore Purchases", comment: "Button"), systemImage: "arrow.clockwise")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.forestPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.sageTint)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    Haptics.selection()
                    showPaywall = true
                } label: {
                    Text(
                        String(
                            format: String(localized: "Unlock Lifetime Pro · %@", comment: "Paywall CTA with price"),
                            storeManager.displayPrice
                        )
                    )
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ForestPrimaryButtonStyle())

                Button {
                    Task {
                        await storeManager.restorePurchases()
                        showRestoreAlert = true
                    }
                } label: {
                    Text(String(localized: "Restore Purchases", comment: "Button"))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.forestPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 2)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .roomQuoteCard()
    }

    private var linksCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "Legal", comment: "Settings section"))
                .font(.headline)
                .foregroundStyle(Color.charcoalText)
            Link(destination: LegalLinks.termsOfUse) {
                settingsRow(
                    title: String(localized: "Terms of Use", comment: "Legal link"),
                    systemImage: "doc.text"
                )
            }
            Link(destination: LegalLinks.privacyPolicy) {
                settingsRow(
                    title: String(localized: "Privacy Policy", comment: "Legal link"),
                    systemImage: "hand.raised"
                )
            }
            Link(destination: LegalLinks.support) {
                settingsRow(
                    title: String(localized: "Support", comment: "Legal link"),
                    systemImage: "questionmark.circle"
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .roomQuoteCard()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "About RoomQuote", comment: "Settings section"))
                .font(.headline)
                .foregroundStyle(Color.charcoalText)
            Text(String(localized: "Offline estimating with no account. Free scans and quantity previews; Pro unlocks whole-home merge, watermark-free drawings, and the full auxiliary list.", comment: "About blurb"))
                .font(.footnote)
                .foregroundStyle(Color.concreteText)
            Text(
                String(
                    format: String(localized: "Version %@", comment: "App version"),
                    Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
                )
            )
            .font(.caption.monospacedDigit())
            .foregroundStyle(Color.concreteText)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .roomQuoteCard()
    }

    private func settingsRow(title: String, systemImage: String) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .font(.subheadline)
                .foregroundStyle(Color.charcoalText)
            Spacer()
            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.concreteText)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .environment(StoreManager.shared)
    .environment(MeasurementSystemManager.shared)
}
