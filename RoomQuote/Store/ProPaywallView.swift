//
//  ProPaywallView.swift
//  RoomQuote
//

import StoreKit
import SwiftUI

struct ProPaywallView: View {
    @Environment(StoreManager.self) private var storeManager
    @Environment(\.dismiss) private var dismiss

    private let benefits: [(icon: String, title: String, detail: String)] = [
        (
            "building.2.fill",
            "Multi-room & whole-home merge savings",
            "Archive 1F/2F levels, merge paint pails and tile boxes across rooms, and see savings clearly."
        ),
        (
            "doc.richtext",
            "Scaled A4 PDF & store comparison sheet",
            "Generate a scaled 2D floor plan (1:50/1:100) plus a purchase sheet with Store A / Store B quote columns."
        ),
        (
            "wrench.and.screwdriver.fill",
            "Auto-linked contractor auxiliaries",
            "Auto-estimates grout sets, tile adhesive, joint compound bags, underlayment, and threshold strips."
        ),
        (
            "yensign.circle.fill",
            "Custom brand prices & quick text lists",
            "Override unit prices, save templates, and copy a clean text list for your contractor."
        ),
    ]

    var body: some View {
        @Bindable var storeManager = storeManager

        ZStack(alignment: .bottom) {
            Color.warmPlasterBg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    header
                    VStack(alignment: .leading, spacing: 16) {
                        titleBlock
                        ForEach(Array(benefits.enumerated()), id: \.offset) { _, item in
                            benefitCard(icon: item.icon, title: item.title, detail: item.detail)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 180)
                }
            }

            purchaseDock
        }
        .alert("Purchase Notice", isPresented: Binding(
            get: { storeManager.errorMessage != nil },
            set: { if !$0 { storeManager.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { storeManager.errorMessage = nil }
        } message: {
            Text(storeManager.errorMessage ?? "")
        }
        .alert("Restore Purchases", isPresented: Binding(
            get: { storeManager.restoreMessage != nil },
            set: { if !$0 { storeManager.restoreMessage = nil } }
        )) {
            Button("OK", role: .cancel) { storeManager.restoreMessage = nil }
        } message: {
            Text(storeManager.restoreMessage ?? "")
        }
        .preferredColorScheme(.light)
        .task {
            storeManager.clearMessages()
            async let products: () = storeManager.loadProducts()
            async let entitlements = storeManager.refreshEntitlements()
            _ = await (products, entitlements)
        }
        .onChange(of: storeManager.isProUnlocked) { _, unlocked in
            if unlocked {
                dismiss()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.cardSurface.opacity(0.9))
                        .frame(width: 32, height: 32)
                        .background(Color.cardSurface.opacity(0.15))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 12) {
                Image(systemName: "ruler.fill")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.arMintHighlight)
                    .frame(width: 48, height: 48)
                    .background(Color.cardSurface.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text("RoomQuote Pro")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color.cardSurface)
                    Text("Lifetime Estimating Toolkit")
                        .font(.subheadline)
                        .foregroundStyle(Color.cardSurface.opacity(0.8))
                }
                Spacer(minLength: 0)
            }

            Text("One-time purchase · Lifetime unlock · No subscription")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.cardSurface)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.terracottaAccent)
                .clipShape(Capsule())
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.forestPrimary, Color.forestDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(edges: .top)
        )
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Avoid buying the wrong paint — pays for itself on one job")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.charcoalText)
            Text("Unlock every pro feature once. Use it on every home — never auto-renews.")
                .font(.subheadline)
                .foregroundStyle(Color.concreteText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func benefitCard(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.forestPrimary)
                .frame(width: 36, height: 36)
                .background(Color.sageTint)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.charcoalText)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Color.concreteText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .roomQuoteCard()
    }

    private var purchaseDock: some View {
        VStack(spacing: 12) {
            if storeManager.isProUnlocked {
                Label(
                    String(localized: "You already own Lifetime Pro."),
                    systemImage: "checkmark.seal.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.forestPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.sageTint)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                Button {
                    Task { await storeManager.purchaseLifetime() }
                } label: {
                    Group {
                        if storeManager.isPurchasing {
                            ProgressView()
                                .tint(Color.cardSurface)
                        } else {
                            Text(
                                String(
                                    format: String(localized: "Unlock Lifetime Pro · %@"),
                                    storeManager.displayPrice
                                )
                            )
                            .font(.body.weight(.semibold).monospacedDigit())
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Color.cardSurface)
                    .background(
                        (storeManager.isPurchasing || storeManager.isRestoring)
                        ? Color.forestDark
                        : Color.forestPrimary
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(storeManager.isPurchasing || storeManager.isRestoring)
                .accessibilityLabel(String(localized: "Unlock Lifetime Pro"))
            }

            Button {
                Task { await storeManager.restorePurchases() }
            } label: {
                HStack(spacing: 6) {
                    if storeManager.isRestoring {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Text(String(localized: "Restore Purchases"))
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color.forestPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .disabled(storeManager.isPurchasing || storeManager.isRestoring || storeManager.isProUnlocked)

            HStack(spacing: 16) {
                Link(String(localized: "Terms of Use"), destination: LegalLinks.termsOfUse)
                Text("·")
                    .foregroundStyle(Color.concreteText)
                Link(String(localized: "Privacy Policy"), destination: LegalLinks.privacyPolicy)
            }
            .font(.caption2)
            .foregroundStyle(Color.concreteText)
            .frame(maxWidth: .infinity)

            Text(String(localized: "One-time purchase. Never auto-renews. Restore on any device with this Apple ID."))
                .font(.caption2)
                .foregroundStyle(Color.concreteText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .background(
            Color.cardSurface
                .shadow(color: Color.forestDark.opacity(0.12), radius: 16, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

#Preview("Paywall") {
    ProPaywallView()
        .environment(StoreManager.shared)
}
