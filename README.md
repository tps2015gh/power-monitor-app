# Standalone Power Monitor for Termux

A self-contained Python script to monitor Android battery status and provide voice notifications for charging progress and power source changes.

## 🌟 Features
- **Voice Notifications**: Thai announcements for charging status and 1% increments.
- **Android System Integration**: Uses Toasts and Notifications.
- **Low Resource Usage**: Optimized for low CPU and I/O.
- **Portable**: Works on any Android phone with Termux.
- **Easy Management**: Includes a menu-driven manager for all tasks.

## 🚀 Installation

1. **Download/Clone** this folder to your Termux home directory.
2. **Install Termux:API**: Ensure you have the [Termux:API app](https://play.google.com/store/apps/details?id=com.termux.api) installed from Play Store or F-Droid.
3. **Run Setup**:
   ```bash
   chmod +x setup.sh start.sh manage.sh
   ./setup.sh
   ```

## 📈 Usage

The easiest way to manage the app is using the Manager script:
```bash
./manage.sh
```

### Manager Options:
- **1) START**: Launches the monitor in the background.
- **2) STOP EVERYTHING**: Kills the app, stops sounds/toasts, and releases wakelocks.
- **3) Status**: Checks if the monitor is currently running.
- **4/5) Volume**: Quickly mute or restore music volume.
- **8) Git Sync**: Quickly update your repository.

## 🛠 Troubleshooting

### 1. Sound/Toasts won't stop even after closing Termux
The monitor runs as a background process. If you close Termux without stopping it, it will continue to run.
**Fix:** Open Termux, run `./manage.sh`, and select **Option 2 (STOP EVERYTHING)**. This will force-kill all monitor and audio processes.

### 2. Menu is invisible or distorted
Some Termux themes or fonts may struggle with complex colors.
**Fix:** The latest `manage.sh` uses a simplified plain-text menu for maximum compatibility. If you still see issues, try running `reset` in your terminal.

### 3. Voice notifications not working
Ensure you have an active internet connection (for gTTS) and that `termux-api` is installed and has the necessary permissions.

---
*Developed with Gemini CLI.*
