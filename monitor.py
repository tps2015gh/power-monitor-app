import subprocess
import json
import time
import os
import traceback
from gtts import gTTS

# --- Configuration ---
DIR_PATH = os.path.dirname(os.path.realpath(__file__))
CONFIG_FILE = os.path.join(DIR_PATH, "config.json")
LOG_FILE = os.path.join(DIR_PATH, "power_monitor.log")
AUDIO_DIR = os.path.join(DIR_PATH, "static", "audio")

if not os.path.exists(AUDIO_DIR):
    os.makedirs(AUDIO_DIR)

def log(msg):
    timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
    formatted_msg = f"[{timestamp}] {msg}"
    try:
        with open(LOG_FILE, "a") as f:
            f.write(formatted_msg + "\n")
    except:
        pass
    print(formatted_msg)

def load_config():
    try:
        if os.path.exists(CONFIG_FILE):
            with open(CONFIG_FILE, 'r') as f:
                return json.load(f)
    except Exception as e:
        log(f"Error loading config: {e}")
    return {
        "notify_every_minute": True,
        "notify_on_1_percent": True,
        "notify_on_plug_change": True,
        "poll_interval": 5
    }

def get_battery_status():
    try:
        result = subprocess.run(['termux-battery-status'], capture_output=True, text=True, timeout=5)
        return json.loads(result.stdout)
    except Exception as e:
        log(f"Error getting battery status: {e}")
        return None

def speak(message):
    """Generates and plays TTS directly without needing a separate server."""
    try:
        filename = "alert.mp3"
        filepath = os.path.join(AUDIO_DIR, filename)
        
        # Generate MP3
        tts = gTTS(text=message, lang='th')
        tts.save(filepath)
        
        # Play MP3 (Non-blocking)
        subprocess.Popen(['termux-media-player', 'play', filepath], 
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception as e:
        log(f"TTS Error: {e}")

def show_toast(message):
    try:
        subprocess.Popen(['termux-toast', '-s', message])
    except:
        pass

def show_notification(title, message):
    try:
        subprocess.run(['termux-notification', '-t', title, '-c', message, '--id', 'power_monitor'], timeout=5)
    except:
        pass

def get_current_amp(data):
    raw_current = abs(data.get("current", 0))
    if raw_current > 10000: # uA
        return raw_current / 1000000.0
    return raw_current / 1000.0 # mA

def monitor_power():
    log("Standalone Power Monitor starting...")
    
    initial_data = get_battery_status()
    if not initial_data:
        log("CRITICAL: Failed to get battery status. Termux:API might be missing.")
        return

    last_status = initial_data.get("plugged")
    last_percentage = initial_data.get("percentage")
    current_amp = get_current_amp(initial_data)
    last_periodic_update = time.time()
    
    status_map = {
        "UNPLUGGED": "ขณะนี้ใช้แบตเตอรี่",
        "PLUGGED_AC": "ชาร์จไฟบ้าน",
        "PLUGGED_USB": "ชาร์จยูเอสบี",
        "PLUGGED_WIRELESS": "ชาร์จไร้สาย"
    }
    status_thai = status_map.get(last_status, last_status)
    
    start_msg = f"เริ่มระบบติดตามพลังงานแล้วครับ {status_thai} แบตเตอรี่ {last_percentage} เปอร์เซ็นต์"
    if last_status != "UNPLUGGED":
        start_msg += f" กระแสไฟ {current_amp:.2f} แอมป์"
    
    log(f"Activation: {start_msg}")
    speak(start_msg)
    show_toast(start_msg)
    
    config = load_config()
    config_reload_counter = 0

    while True:
        try:
            config_reload_counter += 1
            if config_reload_counter >= 10:
                config = load_config()
                config_reload_counter = 0

            status_data = get_battery_status()
            if not status_data:
                time.sleep(5)
                continue
                
            current_status = status_data.get("plugged")
            current_percentage = status_data.get("percentage", 0)
            current_amp = get_current_amp(status_data)
            current_time = time.time()
            
            # 1. Power Source Change
            if current_status != last_status:
                log(f"Status change: {last_status} -> {current_status}")
                if config.get("notify_on_plug_change", True):
                    if current_status != "UNPLUGGED":
                        title = "เสียบสายชาร์จแล้ว"
                        msg = f"แบตเตอรี่: {current_percentage}% | กระแส: {current_amp:.2f} A"
                        voice_msg = f"เสียบสายชาร์จแล้วครับ แบตเตอรี่ {current_percentage} เปอร์เซ็นต์ กระแสไฟ {current_amp:.2f} แอมป์"
                    else:
                        title = "ถอดสายชาร์จแล้ว"
                        msg = f"ขณะนี้ใช้แบตเตอรี่ | แบตเตอรี่: {current_percentage}%"
                        voice_msg = f"ถอดสายชาร์จแล้วครับ แบตเตอรี่เหลือ {current_percentage} เปอร์เซ็นต์"
                    
                    speak(voice_msg)
                    show_toast(voice_msg)
                    show_notification(title, msg)
                last_periodic_update = current_time 
            
            # 2. Percentage Increase
            elif current_status != "UNPLUGGED" and current_percentage > last_percentage:
                log(f"Percentage increased: {last_percentage}% -> {current_percentage}%")
                if config.get("notify_on_1_percent", True):
                    msg = f"แบตเตอรี่เพิ่มขึ้นเป็น {current_percentage} เปอร์เซ็นต์แล้วครับ"
                    speak(msg)
                    show_toast(msg)
                    show_notification("สถานะแบตเตอรี่", msg)
                last_periodic_update = current_time

            # 3. Periodic Update (60s)
            elif current_status != "UNPLUGGED" and config.get("notify_every_minute", True) and (current_time - last_periodic_update) >= 60:
                msg = f"ชาร์จอยู่ครับ แบตเตอรี่ {current_percentage} เปอร์เซ็นต์ กระแส {current_amp:.2f} แอมป์"
                log(f"Periodic update: {current_percentage}%, {current_amp:.2f}A")
                speak(msg)
                show_toast(msg)
                show_notification("สรุปการชาร์จ", msg)
                last_periodic_update = current_time
                
            last_status = current_status
            last_percentage = current_percentage
            
        except Exception as e:
            log(f"Error in loop: {e}")
            
        time.sleep(config.get("poll_interval", 5))

if __name__ == "__main__":
    monitor_power()
