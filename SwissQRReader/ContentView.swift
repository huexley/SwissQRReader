//
//  ContentView.swift
//  SwissQRReader
//
//  Main view with drop zone and screen capture button
//

import SwiftUI
import AppKit
import CoreImage
import UserNotifications

struct ContentView: View {
    @State private var isDragging = false
    @State private var statusMessage = "Glisser le PDF ici"
    @State private var isSuccess = false
    @State private var isProcessing = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Titre
            HStack {
                Image(systemName: "qrcode")
                    .font(.title2)
                Text("Swiss QR Reader")
                    .font(.headline)
            }
            .padding(.top, 8)
            
            // Zone de drop
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        isDragging ? Color.accentColor : Color.gray.opacity(0.4),
                        style: StrokeStyle(lineWidth: 2, dash: [8])
                    )
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isDragging ? Color.accentColor.opacity(0.1) : Color.gray.opacity(0.05))
                    )
                
                VStack(spacing: 12) {
                    if isProcessing {
                        ProgressView()
                            .scaleEffect(1.2)
                    } else {
                        Image(systemName: isSuccess ? "checkmark.circle.fill" : "doc.badge.plus")
                            .font(.system(size: 36))
                            .foregroundColor(isSuccess ? .green : .secondary)
                        
                        Text(statusMessage)
                            .font(.callout)
                            .foregroundColor(isSuccess ? .green : .secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
            }
            .frame(height: 120)
            .onDrop(of: [.fileURL], isTargeted: $isDragging) { providers in
                handleDrop(providers: providers)
                return true
            }
            
            // Bouton de capture d'écran
            Button(action: captureScreen) {
                HStack {
                    Image(systemName: "camera.viewfinder")
                    Text("Capturer sur l'écran")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isProcessing)
            
            // Bouton quitter
            HStack {
                Spacer()
                Button("Quitter") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .font(.caption)
            }
            .padding(.bottom, 4)
        }
        .padding()
        .frame(width: 320, height: 280)
    }
    
    // MARK: - Gestion du Drop
    
    private func handleDrop(providers: [NSItemProvider]) {
        guard let provider = providers.first else { return }
        
        provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, error in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else {
                DispatchQueue.main.async {
                    showError("Impossible de lire le PDF")
                }
                return
            }
            
            DispatchQueue.main.async {
                processFile(url: url)
            }
        }
    }
    
    private func processFile(url: URL) {
        isProcessing = true
        statusMessage = "Traitement..."
        
        DispatchQueue.global(qos: .userInitiated).async {
            var qrContent: String?
            
            let ext = url.pathExtension.lowercased()
            
            if ext == "pdf" {
                qrContent = extractQRFromPDF(url: url)
            } else if ["png", "jpg", "jpeg", "tiff", "bmp"].contains(ext) {
                if let image = NSImage(contentsOf: url) {
                    qrContent = extractQRFromImage(image: image)
                }
            }
            
            DispatchQueue.main.async {
                isProcessing = false
                
                if let content = qrContent {
                    copyToClipboard(content)
                    showSuccess("QR Code copié !")
                    showNotification(title: "Swiss QR Reader", message: "Contenu du QR code copié")
                } else {
                    showError("QR Code introuvable")
                }
            }
        }
    }
    
    // MARK: - Capture d'écran
    
    private func captureScreen() {
        // Fermer le popover
        if let appDelegate = NSApp.delegate as? AppDelegate {
            appDelegate.closePopover()
        }
        
        // Petit délai pour laisser le popover se fermer
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            performScreenCapture()
        }
    }
    
    private func performScreenCapture() {
        // Utiliser screencapture en mode interactif
        let task = Process()
        task.launchPath = "/usr/sbin/screencapture"
        
        let tempPath = NSTemporaryDirectory() + "swissqr_capture_\(UUID().uuidString).png"
        task.arguments = ["-i", "-s", tempPath]
        
        task.terminationHandler = { process in
            DispatchQueue.main.async {
                if FileManager.default.fileExists(atPath: tempPath) {
                    // La capture peut montrer un bulletin de versement (IBAN, adresse) : on la lit en mémoire puis on la
                    // supprime tout de suite, quoi qu'il arrive ensuite (avant, elle restait sur le disque si l'image
                    // ne se chargeait pas).
                    let captured = (try? Data(contentsOf: URL(fileURLWithPath: tempPath))).flatMap { NSImage(data: $0) }
                    try? FileManager.default.removeItem(atPath: tempPath)
                    if let image = captured {
                        self.isProcessing = true
                        self.statusMessage = "Traitement..."
                        
                        DispatchQueue.global(qos: .userInitiated).async {
                            let qrContent = extractQRFromImage(image: image)
                            
                            DispatchQueue.main.async {
                                self.isProcessing = false
                                
                                if let content = qrContent {
                                    copyToClipboard(content)
                                    self.showSuccess("QR Code copié!")
                                    showNotification(title: "Swiss QR Reader", message: "Contenu du QR code copié")
                                } else {
                                    self.showError("QR code introuvable")
                                }
                            }
                        }
                    } else {
                        self.showError("Capture illisible")
                    }
                } else {
                    // L'utilisateur a annulé la capture
                    self.statusMessage = "Capture annulée"
                }
            }
        }
        
        try? task.run()
    }
    
    // MARK: - Helpers UI
    
    private func showSuccess(_ message: String) {
        isSuccess = true
        statusMessage = message
        
        // Reset after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            isSuccess = false
            statusMessage = "Glisser un PDF ici"
        }
    }
    
    private func showError(_ message: String) {
        isSuccess = false
        statusMessage = message
        
        // Reset after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            statusMessage = "Glisser un PDF ici"
        }
    }
}

// MARK: - Extraction QR Code

/// Pages à analyser, dans l'ordre : la **dernière** d'abord (la partie paiement d'une QR-facture suisse est toujours
/// sur la dernière page), puis les 3 premières. Vide pour un PDF sans page.
func pagesToScan(pageCount n: Int) -> [Int] {
    guard n >= 1 else { return [] }
    return [n] + (1...min(n, 3)).filter { $0 != n }
}

func extractQRFromPDF(url: URL) -> String? {
    guard let pdfDocument = CGPDFDocument(url as CFURL) else { return nil }
    
    for pageNum in pagesToScan(pageCount: pdfDocument.numberOfPages) {
        guard let page = pdfDocument.page(at: pageNum) else { continue }
        
        let pageRect = page.getBoxRect(.mediaBox)
        let scale: CGFloat = 3.0 // Haute résolution pour meilleure détection
        
        let width = Int(pageRect.width * scale)
        let height = Int(pageRect.height * scale)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { continue }
        
        context.setFillColor(NSColor.white.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.scaleBy(x: scale, y: scale)
        context.drawPDFPage(page)
        
        guard let cgImage = context.makeImage() else { continue }
        
        let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: width, height: height))
        
        if let qrContent = extractQRFromImage(image: nsImage) {
            return qrContent
        }
    }
    
    return nil
}

func extractQRFromImage(image: NSImage) -> String? {
    guard let tiffData = image.tiffRepresentation,
          let ciImage = CIImage(data: tiffData) else { return nil }
    
    let context = CIContext()
    let options: [String: Any] = [CIDetectorAccuracy: CIDetectorAccuracyHigh]
    
    guard let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: context, options: options) else {
        return nil
    }
    
    let features = detector.features(in: ciImage)
    
    for feature in features {
        if let qrFeature = feature as? CIQRCodeFeature,
           let messageString = qrFeature.messageString {
            // Vérifier si c'est un Swiss QR Code (commence par SPC)
            if messageString.hasPrefix("SPC") {
                return messageString
            }
        }
    }
    
    // Si aucun Swiss QR trouvé, retourner le premier QR trouvé
    for feature in features {
        if let qrFeature = feature as? CIQRCodeFeature,
           let messageString = qrFeature.messageString {
            return messageString
        }
    }
    
    return nil
}

// MARK: - Clipboard & Notifications

func copyToClipboard(_ string: String) {
    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.setString(string, forType: .string)
}

func showNotification(title: String, message: String) {
    let center = UNUserNotificationCenter.current()
    
    center.requestAuthorization(options: [.alert, .sound]) { granted, error in
        guard granted else { return }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        center.add(request)
    }
}

#Preview {
    ContentView()
}
