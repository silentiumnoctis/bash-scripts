#!/bin/bash
read -p "Enter website (example.com): " site

read -p "Run whois? (Y/N): " whois_choice
if [[ $whois_choice == "Y" ]]; then
    whois $site
fi

read -p "Run dig? (Y/N): " dig_choice
if [[ $dig_choice == "Y" ]]; then
    dig $site
fi

read -p "Run nmap scan? (Y/N): " nmap_choice
if [[ $nmap_choice == "Y" ]]; then
    nmap -sV $site
fi

read -p "Run wafw00f? (Y/N): " waf_choice
if [[ $waf_choice == "Y" ]]; then
    wafw00f http://$site
fi
