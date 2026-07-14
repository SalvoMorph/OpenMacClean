# OpenMacClean 🧹✨

An ultra-fast, free, and open-source utility designed to optimize and clean your Mac safely. Built natively in Swift and SwiftUI, **OpenMacClean** provides a stunning, high-performance alternative to bloated, paid cleaning software.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Platform](https://img.shields.io/badge/platform-macOS-lightgrey.svg)]()
[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)]()

---

## 🌟 Why OpenMacClean?

The Mac App Store is filled with system utilities that promise to free up space but end up behind heavy paywalls, require subscriptions, or slow down your system with background daemons. 

**OpenMacClean** is built for the community:
*   **100% Free & Open Source:** No hidden costs, no ads, no trackers.
*   **Stunning LiquidGlass UI:** A beautiful, responsive interface utilizing macOS native translucency and fluid animations.
*   **Privacy & Safety First:** Zero background data collection. Sandboxed where possible, with explicit safeguarding rules to prevent accidental file deletion.
*   **Blazing Fast Performance:** Leverages modern Swift Concurrency (`async/await`) to run intensive scanning processes without locking up your Mac.

---

## 🛠️ Features

### 🚀 Fast Cleanup
*   **Caches & Logs:** Safely flushes system, user, and crash logs.
*   **Browser Cache Purge:** Cleans deep caches for Safari, Google Chrome, Firefox, Microsoft Edge, and Brave Browser.
*   **Developer Sandbox:** Instantly free up gigabytes of Xcode junk (DerivedData, Archives, older iOS simulator assets).
*   **Trash Bin:** Fast empty of `~/.Trash`.

### 📂 File Management
*   **Duplicate Finder:** Uses a secure, two-stage matching algorithm (File Size Check ➡️ Cryptographic SHA256 Hash Comparison) to guarantee 100% accuracy.
*   **Large & Old Files:** Lists files sorted by age and size (e.g., > 500 MB) with smart visualization categorization.
*   **File Extension Filter:** Instantly filter and locate forgotten `.dmg`, `.pkg`, movie, archive, and PDF files.

### 🛡️ Deep App Uninstaller
Unlike moving an app to the trash, the Deep Uninstaller scans for associated support files, including:
*   Application Support folders
*   Local Preferences (`.plist` files)
*   Saved application states and cache folders

### 📊 Real-Time Monitor
*   **CPU:** Live monitoring using lightweight system API calls.
*   **Memory:** Active, Wired, Inactive, and Free memory breakdown.

---

## 🏗️ Tech Stack

*   **Language:** Swift 6
*   **UI Framework:** SwiftUI (LiquidGlass Design System)
*   **Concurrency:** Swift Concurrency (`async`/`await`, Actors)
*   **Testing:** Swift Testing (Native framework)
*   **Architecture:** Clean MVVM

---

## 💻 Installation & Compilation

Since the app is fully open source, you can build it yourself using Xcode:

1. Clone the repository:
   ```bash
   git clone [https://github.com/yourusername/OpenMacClean.git](https://github.com/yourusername/OpenMacClean.git)