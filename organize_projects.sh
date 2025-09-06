#!/bin/bash
#
# IntelliJ Project Organizer
#
# A script to sort projects from a source directory into two destination
# directories and automatically update the JetBrains IDE's recent projects list.
#

# --- CONFIGURATION ---
# ⚠️ ADAPT THESE VARIABLES TO YOUR SYSTEM AND NEEDS

# 1. Set the absolute path to your IDE's configuration file.
#    Common locations:
#    - macOS: "$HOME/Library/Application Support/JetBrains/<IDE_Version>/options/recentProjects.xml"
#    - Linux: "$HOME/.config/JetBrains/<IDE_Version>/options/recentProjects.xml"
#    - Windows (via WSL): "/mnt/c/Users/<User>/AppData/Roaming/JetBrains/<IDE_Version>/options/recentProjects.xml"
CONFIG_FILE="$HOME/.config/JetBrains/IntelliJIdea2025.2/options/recentProjects.xml"

# 2. Define your project directories. Use absolute paths. No trailing slashes.
SOURCE_DIR="$HOME/IdeaProjects"
DEST_DIR_PRIMARY="$HOME/IdeaProjects/work"
DEST_DIR_SECONDARY="$HOME/IdeaProjects/personal"

# 3. List the base folder names of projects to move to the SECONDARY directory.
#    All other projects found in SOURCE_DIR will be moved to the PRIMARY directory.
SECONDARY_PROJECTS=(
  "my-side-project"
  "personal-blog"
  "dotfiles"
)

# --- SCRIPT LOGIC ---

# Ensure the configuration file exists before proceeding.
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Error: Configuration file not found at: $CONFIG_FILE"
    echo "Please update the CONFIG_FILE variable in the script."
    exit 1
fi

echo "This script will move projects and modify your IDE's configuration."
echo "Source: $SOURCE_DIR"
echo "  -> Primary Destination: $DEST_DIR_PRIMARY"
echo "  -> Secondary Destination: $DEST_DIR_SECONDARY"
echo ""
read -p "🛑 IntelliJ must be closed. Are you sure you want to continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Operation cancelled."
    exit 1
fi

# Create a timestamped backup of the config file for safety.
cp "$CONFIG_FILE" "$CONFIG_FILE.bak.$(date +%F-%H%M%S)"

# Create destination directories if they don't exist.
mkdir -p "$DEST_DIR_PRIMARY"
mkdir -p "$DEST_DIR_SECONDARY"

# Loop through every item in the source directory.
for source_path in "$SOURCE_DIR"/*; do
  # Skip anything that isn't a directory or is one of our destination folders.
  if [ ! -d "$source_path" ] || [[ "$source_path" == "$DEST_DIR_PRIMARY" ]] || [[ "$source_path" == "$DEST_DIR_SECONDARY" ]]; then
    continue
  fi

  project_name=$(basename "$source_path")
  is_secondary=false

  # Check if the current project is in the secondary list.
  for secondary_project in "${SECONDARY_PROJECTS[@]}"; do
    if [[ "$project_name" == "$secondary_project" ]]; then
      is_secondary=true
      break
    fi
  done

  # Determine the destination path and name.
  if [ "$is_secondary" = true ]; then
    dest_path="$DEST_DIR_SECONDARY/$project_name"
    dest_name=$(basename "$DEST_DIR_SECONDARY")
  else
    dest_path="$DEST_DIR_PRIMARY/$project_name"
    dest_name=$(basename "$DEST_DIR_PRIMARY")
  fi

  # Generate paths for sed replacement, substituting $HOME with $USER_HOME$.
  source_path_xml="${source_path/$HOME/\$USER_HOME\$}"
  dest_path_xml="${dest_path/$HOME/\$USER_HOME\$}"

  echo "Moving '$project_name' to '$dest_name'..."
  mv "$source_path" "$dest_path"

  # Update the XML config file. The "|" separator avoids conflicts with "/" in paths.
  sed -i.bak "s|$source_path_xml|$dest_path_xml|g" "$CONFIG_FILE"
done

# Clean up the intermediate .bak file created by sed.
rm "$CONFIG_FILE.bak"

echo "---"
echo "✅ Done! You can now relaunch your IDE."
