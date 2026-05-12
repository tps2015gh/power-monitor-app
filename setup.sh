#!/bin/bash

echo "Starting installation for Standalone Power Monitor..."

# Install Termux packages
pkg update && pkg upgrade -y
pkg install python termux-api -y

# Install Python dependencies
pip install -r requirements.txt

# Ensure directories exist
mkdir -p static/audio

echo "--------------------------------------------------"
echo "Setup Complete!"
echo "Make sure you have the 'Termux:API' app installed on your phone."
echo "Use './start.sh' to begin monitoring."
echo "--------------------------------------------------"
