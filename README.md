How to Run PlatePace:
PlatePace is a locally run iOS application built with SwiftUI, using SwiftData for on-device data storage and HTTPS to access remote AI services like Gemini. I have provided setup instructions detailing how to ensure PlatePace runs correctly, and its services can be accessed through the graphical user interface. PlatePace version 1 requires a Mac with Xcode installed to run and an active internet connection to enable external AI services.

Installation:
1. Make sure that you have a Mac with Xcode installed. This app was developed and tested on macOS Sequoia 15.6 using Xcode 16.4. I would recommend the same or a newer version to ensure compatibility. 
Please note that if Xcode is not already installed, the initial setup may require more than 10 GB of disk space. While the current version is intended for development and testing, I hope upcoming versions will be optimized for lightweight deployment on iPhone devices.
2. Download PlatePace as a zip file from the Git Depository listed above and extract it. (The link to this repository can also be found in section 11. Bibliography).
from the Git repository linked above, then extract the contents. A reference to this repository is also included in Section 11 (Bibliography).
3. Open Xcode. Choose file and select the .xcodeproj file in the project folder.
4. Make sure the target device is set to a simulator (e.g., iPhone 16). The app was tested using iPhone 16 Pro - iOS 18.5 simulator.
5. An internet connection is required for AI-related features. 
6. You should now be able to run the program.

Running:
1. Click the Build & Run button in the Xcode toolbar to run the program. Wait a second and the app should launch automatically in the selected simulator. If the GUI does not appear in the foreground, please check the Dock to see if the app is running in the background.
2. PlatePace is now ready to use.

Using:
PlatePace has four main tabs: Home, Mode, History, and Settings.
On the Home page, users can manually select or load parameters and tap Start to begin a chewing session with visual and auditory cues.
The Mode tab displays saved parameter presets that can be reused for future sessions.
The History tab provides a record of past eating sessions.
AI-powered suggestions (eating time estimation and rhythm recommendation) are available on the Home tab and require internet access. Before using AI features, users should fill in personal details under Settings.

AI-powered features:
If the AI-powered features are not working, it may be due to an expired or invalid Gemini API key.
Please ensure that a valid Gemini API key is available. You can obtain a new key from Google AI Studio.
