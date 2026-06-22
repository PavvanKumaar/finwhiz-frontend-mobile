import re
import os

files = [
    r'c:\Users\inbox\Downloads\finwhiz_flutter\finwhiz\lib\features\budget\budget_screen.dart',
    r'c:\Users\inbox\Downloads\finwhiz_flutter\finwhiz\lib\features\analytics\analytics_screen.dart'
]

for file_path in files:
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Import google_fonts if not exists
    if "import 'package:google_fonts/google_fonts.dart';" not in content:
        # Add after material.dart
        content = re.sub(
            r"(import 'package:flutter/material\.dart';)",
            r"\1\nimport 'package:google_fonts/google_fonts.dart';",
            content
        )

    # Remove const before Text and TextSpan since GoogleFonts.inter is not const
    content = re.sub(r'const\s+Text\(', 'Text(', content)
    content = re.sub(r'const\s+TextSpan\(', 'TextSpan(', content)
    
    # Replace TextStyle with GoogleFonts.inter
    content = re.sub(r'const\s+TextStyle\(', 'GoogleFonts.inter(', content)
    content = re.sub(r'TextStyle\(', 'GoogleFonts.inter(', content)

    # Remove the borders
    content = re.sub(r'border:\s*Border\.all\(color:\s*theme\.colorScheme\.outlineVariant\),?', '', content)
    content = re.sub(r'border:\s*Border\.all\(color:\s*outlineVariant\),?', '', content)

    # Save
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(content)

print("Updates applied.")
