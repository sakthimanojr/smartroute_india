import os
import re

dir_path = r'c:\SmartRoute\smartroute_india\lib'

for root, _, files in os.walk(dir_path):
    for file in files:
        if file.endswith('.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            
            new_content = content
            # Map Redesign
            new_content = new_content.replace(
                "urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'", 
                "urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', subdomains: const ['a', 'b', 'c', 'd']"
            )
            # Add subdomains parameter if it replaced
            
            # Since some might not have subdomains easily injectible this way, let's use regex
            new_content = re.sub(
                r"TileLayer\(\s*urlTemplate:\s*'https://tile\.openstreetmap\.org/\{z\}/\{x\}/\{y\}\.png',\s*userAgentPackageName:\s*'com\.smartroute\.india'\s*\)",
                r"TileLayer(urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', subdomains: const ['a','b','c','d'], userAgentPackageName: 'com.smartroute.india')",
                new_content
            )

            if new_content != content:
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                print(f'Updated map in {file}')
