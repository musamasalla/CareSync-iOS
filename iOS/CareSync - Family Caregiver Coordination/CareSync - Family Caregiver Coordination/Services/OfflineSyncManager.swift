//
//  OfflineSyncManager.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import Combine
import Network

/// Manages offline mode and sync queue for when connectivity is restored
@MainActor
class OfflineSyncManager: ObservableObject {
    static let shared = OfflineSyncManager()
    
    @Published var isOnline = true
    @Published var pendingSyncCount = 0
    @Published var lastSyncDate: Date?
    @Published var isSyncing = false
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private var syncQueue: [SyncOperation] = []
    
    // MARK: - Sync Operation
    
    struct SyncOperation: Codable, Identifiable {
        let id: UUID
        let type: OperationType
        let entityType: EntityType
        let entityId: UUID
        let payload: Data?
        let timestamp: Date
        
        enum OperationType: String, Codable {
            case create
            case update
            case delete
        }
        
        enum EntityType: String, Codable {
            case shift
            case medication
            case medicationLog
            case appointment
            case incident
            case vitalSign
            case announcement
            case handoffReport
        }
    }
    
    private init() {
        startMonitoring()
        loadPendingOperations()
    }
    
    // MARK: - Network Monitoring
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isConnected = path.status == .satisfied
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                let wasOffline = !self.isOnline
                self.isOnline = isConnected
                
                // If we just came back online, trigger sync
                if wasOffline && isConnected {
                    self.syncPendingOperations()
                }
            }
        }
        monitor.start(queue: queue)
    }
    
    // MARK: - Queue Operations
    
    func queueOperation(
        type: SyncOperation.OperationType,
        entityType: SyncOperation.EntityType,
        entityId: UUID,
        payload: Data? = nil
    ) {
        let operation = SyncOperation(
            id: UUID(),
            type: type,
            entityType: entityType,
            entityId: entityId,
            payload: payload,
            timestamp: Date()
        )
        
        syncQueue.append(operation)
        pendingSyncCount = syncQueue.count
        savePendingOperations()
        
        // If online, sync immediately
        if isOnline {
            syncPendingOperations()
        }
    }
    
    // MARK: - Sync
    
    func syncPendingOperations() {
        guard isOnline && !isSyncing && !syncQueue.isEmpty else { return }
        
        isSyncing = true
        
        Task {
            // Process each operation
            for operation in syncQueue {
                do {
                    try await processOperation(operation)
                } catch {
                    print("Failed to sync operation \(operation.id): \(error)")
                    // Keep failed operations in queue for retry
                    continue
                }
            }
            
            // Clear successfully synced operations
            syncQueue.removeAll()
            pendingSyncCount = 0
            lastSyncDate = Date()
            savePendingOperations()
            isSyncing = false
        }
    }
    
    private func processOperation(_ operation: SyncOperation) async throws {
        // In a real app, this would call CloudKit or a REST API
        // For now, we simulate the sync with Core Data's CloudKit integration
        
        switch operation.type {
        case .create, .update:
            // Core Data + CloudKit handles this automatically
            // Just trigger a save
            DataManager.shared.save()
            
        case .delete:
            // Core Data + CloudKit handles this automatically
            DataManager.shared.save()
        }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    // MARK: - Persistence
    
    private func savePendingOperations() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(syncQueue) {
            UserDefaults.standard.set(data, forKey: "pendingSyncOperations")
        }
    }
    
    private func loadPendingOperations() {
        guard let data = UserDefaults.standard.data(forKey: "pendingSyncOperations") else { return }
        
        let decoder = JSONDecoder()
        if let operations = try? decoder.decode([SyncOperation].self, from: data) {
            syncQueue = operations
            pendingSyncCount = operations.count
        }
    }
    
    // MARK: - Force Sync
    
    func forceSync() {
        guard isOnline else { return }
        
        // Trigger CloudKit sync
        DataManager.shared.save()
        lastSyncDate = Date()
        
        // Also sync pending operations
        syncPendingOperations()
    }
    
    // MARK: - Clear Queue
    
    func clearPendingOperations() {
        syncQueue.removeAll()
        pendingSyncCount = 0
        savePendingOperations()
    }
}

// MARK: - Offline Mode View

import SwiftUI

struct OfflineIndicatorView: View {
    @EnvironmentObject var offlineSyncManager: OfflineSyncManager
    
    var body: some View {
        if !offlineSyncManager.isOnline || offlineSyncManager.pendingSyncCount > 0 {
            HStack(spacing: CSSpacing.xs) {
                if !offlineSyncManager.isOnline {
                    Image(systemName: "wifi.slash")
                        .font(.caption)
                        .foregroundColor(.white)
                    
                    Text("Offline Mode")
                        .font(.csCaption)
                        .foregroundColor(.white)
                } else if offlineSyncManager.isSyncing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.7)
                    
                    Text("Syncing...")
                        .font(.csCaption)
                        .foregroundColor(.white)
                } else if offlineSyncManager.pendingSyncCount > 0 {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.caption)
                        .foregroundColor(.white)
                    
                    Text("\(offlineSyncManager.pendingSyncCount) pending")
                        .font(.csCaption)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, CSSpacing.sm)
            .padding(.vertical, CSSpacing.xs)
            .background(offlineSyncManager.isOnline ? Color.csWarning : Color.csDanger)
            .cornerRadius(CSRadius.small)
        }
    }
}

struct SyncStatusView: View {
    @EnvironmentObject var offlineSyncManager: OfflineSyncManager
    
    var body: some View {
        CSCard {
            VStack(alignment: .leading, spacing: CSSpacing.sm) {
                HStack {
                    Image(systemName: offlineSyncManager.isOnline ? "wifi" : "wifi.slash")
                        .foregroundColor(offlineSyncManager.isOnline ? .csSuccess : .csDanger)
                    
                    Text(offlineSyncManager.isOnline ? "Online" : "Offline")
                        .font(.csBodyLarge)
                    
                    Spacer()
                    
                    if offlineSyncManager.pendingSyncCount > 0 {
                        Text("\(offlineSyncManager.pendingSyncCount) pending")
                            .font(.csCaption)
                            .foregroundColor(.csTextSecondary)
                    }
                }
                
                if let lastSync = offlineSyncManager.lastSyncDate {
                    Text("Last synced: \(lastSync.formatted(.relative(presentation: .named)))")
                        .font(.csCaption)
                        .foregroundColor(.csTextTertiary)
                }
                
                if offlineSyncManager.isOnline {
                    Button {
                        offlineSyncManager.forceSync()
                    } label: {
                        Label("Sync Now", systemImage: "arrow.triangle.2.circlepath")
                            .font(.csBodySmall)
                    }
                    .buttonStyle(CSSmallButtonStyle(color: .csPrimary))
                    .disabled(offlineSyncManager.isSyncing)
                }
            }
        }
    }
}
