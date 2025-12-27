//
//  BiometricAuthService.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import LocalAuthentication
import SwiftUI
import Combine

/// Manages Face ID / Touch ID authentication for the app
@MainActor
class BiometricAuthService: ObservableObject {
    static let shared = BiometricAuthService()
    
    @Published var isLocked: Bool = false
    @Published var biometricType: BiometricType = .none
    @Published var authError: String?
    
    @AppStorage("useBiometrics") private var useBiometrics: Bool = false
    @AppStorage("lockOnBackground") private var lockOnBackground: Bool = true
    
    enum BiometricType {
        case none
        case faceID
        case touchID
        
        var icon: String {
            switch self {
            case .faceID: return "faceid"
            case .touchID: return "touchid"
            case .none: return "lock.fill"
            }
        }
        
        var name: String {
            switch self {
            case .faceID: return "Face ID"
            case .touchID: return "Touch ID"
            case .none: return "Passcode"
            }
        }
    }
    
    private let context = LAContext()
    
    init() {
        checkBiometricType()
        if useBiometrics {
            isLocked = true
        }
    }
    
    // MARK: - Public Methods
    
    /// Check what biometric authentication is available
    func checkBiometricType() {
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            switch context.biometryType {
            case .faceID:
                biometricType = .faceID
            case .touchID:
                biometricType = .touchID
            case .opticID:
                biometricType = .faceID // Treat OpticID like FaceID
            @unknown default:
                biometricType = .none
            }
        } else {
            biometricType = .none
        }
    }
    
    /// Check if biometrics are available on this device
    var isBiometricAvailable: Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }
    
    /// Authenticate using biometrics
    func authenticate() async -> Bool {
        let context = LAContext()
        var error: NSError?
        
        // Check if biometric authentication is available
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            await MainActor.run {
                authError = error?.localizedDescription ?? "Biometric authentication not available"
            }
            return false
        }
        
        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Unlock CareSync to access care information"
            )
            
            await MainActor.run {
                if success {
                    isLocked = false
                    authError = nil
                }
            }
            
            return success
        } catch {
            await MainActor.run {
                authError = error.localizedDescription
            }
            return false
        }
    }
    
    /// Lock the app
    func lock() {
        if useBiometrics {
            isLocked = true
        }
    }
    
    /// Handle app going to background
    func handleBackground() {
        if useBiometrics && lockOnBackground {
            isLocked = true
        }
    }
    
    /// Enable or disable biometric authentication
    func setBiometricsEnabled(_ enabled: Bool) {
        useBiometrics = enabled
        if enabled {
            isLocked = true
        } else {
            isLocked = false
        }
    }
}

// MARK: - Lock Screen View

struct LockScreenView: View {
    @EnvironmentObject var authService: BiometricAuthService
    @State private var isAuthenticating = false
    
    var body: some View {
        ZStack {
            // Background
            Color.csBackground
                .ignoresSafeArea()
            
            VStack(spacing: CSSpacing.xl) {
                Spacer()
                
                // App Icon
                Image(systemName: "heart.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.csPrimary)
                
                Text("CareSync")
                    .font(.csDisplayMedium)
                
                Text("Locked")
                    .font(.csBodyMedium)
                    .foregroundColor(.csTextSecondary)
                
                Spacer()
                
                // Unlock Button
                Button {
                    authenticateUser()
                } label: {
                    HStack(spacing: CSSpacing.sm) {
                        if isAuthenticating {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: authService.biometricType.icon)
                                .font(.title2)
                        }
                        
                        Text("Unlock with \(authService.biometricType.name)")
                            .font(.csBodyLarge)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.csPrimary)
                    .foregroundColor(.white)
                    .cornerRadius(CSRadius.large)
                }
                .disabled(isAuthenticating)
                .padding(.horizontal, CSSpacing.xl)
                
                // Error message
                if let error = authService.authError {
                    Text(error)
                        .font(.csCaption)
                        .foregroundColor(.csDanger)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Spacer()
                    .frame(height: 60)
            }
        }
        .onAppear {
            // Auto-authenticate on appear
            authenticateUser()
        }
    }
    
    private func authenticateUser() {
        isAuthenticating = true
        Task {
            _ = await authService.authenticate()
            isAuthenticating = false
        }
    }
}

// MARK: - Biometric Toggle Setting

struct BiometricSettingRow: View {
    @EnvironmentObject var authService: BiometricAuthService
    @AppStorage("useBiometrics") private var useBiometrics: Bool = false
    
    var body: some View {
        if authService.isBiometricAvailable {
            Toggle(isOn: $useBiometrics) {
                HStack {
                    Image(systemName: authService.biometricType.icon)
                        .foregroundColor(.csPrimary)
                    Text("Use \(authService.biometricType.name)")
                }
            }
            .onChange(of: useBiometrics) { _, newValue in
                authService.setBiometricsEnabled(newValue)
            }
        } else {
            HStack {
                Image(systemName: "lock.fill")
                    .foregroundColor(.csTextTertiary)
                Text("Biometrics not available")
                    .foregroundColor(.csTextSecondary)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    LockScreenView()
        .environmentObject(BiometricAuthService.shared)
}
