#!/bin/bash

INTERFACE="wlan0mon" # Agar tere monitor interface ka naam kuch aur hai, toh yahan badal liyo

#echo "[-] Bhenchod, pehle se chal rahe network services ki gaand maar raha hoon..."
airmon-ng check kill

#echo "[-] Tere ${INTERFACE} ki aatma ko shaanti de raha hoon (interface down)..."
ip link set ${INTERFACE} down

#echo "[-] Monitor mode ka chola utaar raha hoon..."
iwconfig ${INTERFACE} mode managed

#echo "[-] Interface ka naam badal ke wapis wlan0 kar raha hoon, laude..."
ip link set ${INTERFACE} name wlan0

#echo "[+] Ab sab aukaat mein hai. Network services wapis laa raha hoon..."
systemctl start NetworkManager
echo "[+] Ho gaya bhai."
