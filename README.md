# Standalone Power Monitor for Termux

A self-contained Python script to monitor Android battery status and provide voice notifications for charging progress and power source changes.

## 🌟 Features
- **Voice Notifications**: Thai announcements for charging status and 1% increments.
- **Android System Integration**: Uses Toasts and Notifications.
- **Low Resource Usage**: Optimized for low CPU and I/O.
- **Portable**: Works on any Android phone with Termux.

## 🚀 Installation

1. **Download/Clone** this folder to your Termux home directory.
2. **Install Termux:API**: Ensure you have the [Termux:API app](https://play.google.com/store/apps/details?id=com.termux.api) installed from Play Store or F-Droid.
3. **Run Setup**:
   ```bash
   chmod +x setup.sh start.sh
   ./setup.sh
   ```

## 📈 Usage

- **Start Monitor**: `./start.sh`
- **Stop Monitor**: `pkill -f monitor.py`
- **View Logs**: `tail -f power_monitor.log`
- **Configure**: Edit `config.json` to change notification behavior.

---
*Developed with Gemini CLI.*
