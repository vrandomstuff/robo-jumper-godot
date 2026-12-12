# Build the iOS sideload package:
#   1. export the game's PCK,
#   2. move it into templates/iOS template/Payload/Robo Jumper.app/,
#   3. zip Payload/ (the only folder at the zip root) to build/iOS.ipa.
#
# Usage: just ios
# Set GODOT_BIN if godot is not on PATH.

[windows]
set shell := ["powershell.exe", "-NoLogo", "-Command"]

godot := env_var_or_default("GODOT_BIN", "godot")
godot_cmd := if os_family() == "windows" { "& '" + godot + "'" } else { "'" + godot + "'" }

ios:
	{{ if os_family() == "windows" { "New-Item -ItemType Directory -Force -Path 'build' | Out-Null" } else { "mkdir -p 'build'" } }}
	{{ godot_cmd }} --headless --path . --import
	{{ godot_cmd }} --headless --path . --export-pack 'iOS' 'build/Robo Jumper.pck'
	{{ if os_family() == "windows" { "Move-Item -Force 'build/Robo Jumper.pck' 'templates/iOS template/Payload/Robo Jumper.app/Robo Jumper.pck'" } else { "mv -f 'build/Robo Jumper.pck' 'templates/iOS template/Payload/Robo Jumper.app/Robo Jumper.pck'" } }}
	{{ if os_family() == "windows" { "Remove-Item -Force -ErrorAction SilentlyContinue 'build/iOS.ipa'; tar --format zip -c -f 'build/iOS.ipa' -C 'templates/iOS template' Payload" } else { "rm -f 'build/iOS.ipa' && cd 'templates/iOS template' && zip -qry '../../build/iOS.ipa' Payload" } }}
