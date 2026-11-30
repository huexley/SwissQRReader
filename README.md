# Swiss QR Reader

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS-lightgrey" alt="Platform">
  <img src="https://img.shields.io/badge/macOS-13.0+-blue" alt="macOS Version">
  <img src="https://img.shields.io/badge/Swift-5.0-orange" alt="Swift">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="License">
</p>

A lightweight macOS menu bar application to extract and copy Swiss QR-bill (QR-facture) content from PDFs or screen captures.

![Swiss QR Reader Screenshot](screenshot.png)

## Features

- **Drag & Drop** – Drop a PDF invoice onto the app to automatically extract the QR code
- **Screen Capture** – Capture any area of your screen containing a QR code
- **Auto-Copy** – QR code content is instantly copied to your clipboard
- **Notifications** – Get notified when content is successfully copied
- **Menu Bar App** – Stays out of your way, always accessible from the menu bar

## What is a Swiss QR-bill?

The Swiss QR-bill (QR-facture) is the standard payment slip format in Switzerland since 2022, replacing the old orange and red payment slips (BVR). The QR code contains all payment information in a structured format following the [SIX Swiss Payment Standards](https://www.six-group.com/en/products-services/banking-services/payment-standardization/standards/qr-bill.html).

### QR Code Content Structure

The Swiss QR code contains:
- Header (SPC version and encoding)
- Creditor IBAN
- Creditor information (name, address)
- Payment amount and currency (CHF/EUR)
- Debtor information
- Payment reference (QRR, SCOR, or NON)
- Additional information and billing details

## Installation

### Option 1: Download Release
Download the latest `.dmg` or `.zip` from the [Releases](https://github.com/YOUR_USERNAME/SwissQRReader/releases) page.

### Option 2: Build from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/SwissQRReader.git
   cd SwissQRReader
   ```

2. Open in Xcode:
   ```bash
   open SwissQRReader.xcodeproj
   ```

3. Select your Development Team in project settings (Signing & Capabilities)

4. Build and run (`⌘R`)

## Usage

### Drag & Drop Mode
1. Click the QR icon in your menu bar
2. Drag a PDF invoice into the drop zone
3. The QR content is automatically copied to your clipboard
4. Paste (`⌘V`) into your accounting software

### Screen Capture Mode
1. Click the QR icon in your menu bar
2. Click "Capture from screen"
3. Select the area containing the QR code (similar to `⌘⇧4`)
4. The QR content is automatically copied to your clipboard

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0+ (for building from source)

## Permissions

The app requires the following permissions:

| Permission | Reason |
|------------|--------|
| Screen Recording | Required for the screen capture feature |
| File Access | Required to read dropped PDF files |

## Technical Details

- Built with **SwiftUI** and **AppKit**
- Uses **Core Image** (`CIDetector`) for QR code detection
- Renders PDFs at 3x resolution for reliable QR detection
- No external dependencies – pure Apple frameworks

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Roadmap

- [ ] Add parsed view of QR content fields
- [ ] Support for batch processing multiple PDFs
- [ ] Keyboard shortcut for quick capture
- [ ] Localization (French, German, Italian)
- [ ] Homebrew cask installation

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Swiss QR-bill specification by [SIX Group](https://www.six-group.com/)
- Inspired by the need to quickly process Swiss invoices

---

<p align="center">
  Made with ❤️ in Switzerland 🇨🇭
</p>

## Installer
Download `SwissQRReader-<version>-arm64.pkg` from the [Releases](../../releases) page (installs `/Applications/SwissQRReader.app`;
**not signed**: right-click → Open if macOS blocks it). macOS 13+, Apple Silicon. Or open `SwissQRReader.xcodeproj` in Xcode.

## Notes
- The payment part of a Swiss QR-bill is always on the **last** page: the last page of a PDF is scanned first, then the first three pages.
- The screen capture used for the QR detection is read into memory and deleted immediately (it can contain IBAN and address data).
