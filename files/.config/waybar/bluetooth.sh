#!/bin/bash

# 1. Ensure bluetooth power is on
bluetoothctl power on > /dev/null

# 2. Show a quick wofi prompt letting you know it's scanning
echo "Scanning for Bluetooth devices... (Please wait)" | wofi --dmenu --prompt "Status" --width 350 --height 100 &
SCAN_UI_PID=$!

# Scan for devices for 3 seconds in the background
bluetoothctl scan on &
SCAN_PID=$!
sleep 3
kill $SCAN_PID 2>/dev/null
kill $SCAN_UI_PID 2>/dev/null # Close the scanning message window

# 3. Gather paired and discovered devices
devices=$(bluetoothctl devices | awk '{print $2, $3$4$5$6$7$8}')

# If no devices found, show error in wofi and exit
if [ -z "$devices" ]; then
    echo "No Bluetooth devices found." | wofi --dmenu --prompt "Error" --width 350 --height 100
    exit 1
fi

# 4. Format the list and pass it to wofi for selection
selected=$(echo "$devices" | while read -r mac name; do
    echo "$name ($mac)"
done | wofi --dmenu --prompt "Select Bluetooth Device" --width 450 --height 300)

# 5. Extract MAC and connect if user selected something
if [ -n "$selected" ]; then
    mac=$(echo "$selected" | grep -oE '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}')
    
    # Try connecting and show status via wofi
    if bluetoothctl connect "$mac" > /dev/null 2>&1; then
        echo "Successfully connected to $selected!" | wofi --dmenu --prompt "Success" --width 400 --height 100
    else
        echo "Failed to connect to $selected." | wofi --dmenu --prompt "Error" --width 400 --height 100
    fi
fi
