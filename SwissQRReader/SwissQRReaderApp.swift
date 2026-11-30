//
//  SwissQRReaderApp.swift
//  SwissQRReader
//
//  A lightweight macOS menu bar app to extract and copy
//  Swiss QR-bill (QR-facture) content from PDFs or screen captures.
//
//  https://github.com/huexley/SwissQRReader
//  MIT License
//

import SwiftUI
import AppKit

@main
struct SwissQRReaderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var popover: NSPopover?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Créer l'item dans la menu bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "qrcode", accessibilityDescription: "Swiss QR Reader")
            button.action = #selector(togglePopover)
            button.target = self
            
            // Permettre le drag & drop sur l'icône
            button.window?.registerForDraggedTypes([.fileURL])
        }
        
        // Créer le popover
        popover = NSPopover()
        popover?.contentSize = NSSize(width: 320, height: 280)
        popover?.behavior = .transient
        popover?.contentViewController = NSHostingController(rootView: ContentView())
        
        // Cacher l'icône du dock
        NSApp.setActivationPolicy(.accessory)
    }
    
    @objc func togglePopover() {
        guard let button = statusItem?.button, let popover = popover else { return }
        
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    
    func closePopover() {
        popover?.performClose(nil)
    }
}
