# IntelliJ Project Organizer

A simple Bash script to reorganize your IntelliJ IDEA (or other JetBrains IDE) project directories and automatically update the IDE's "Recent Projects" list to reflect the new locations.

This is useful when you want to sort a large number of projects into subfolders (e.g., `work`, `personal`, `archive`) without manually re-opening each one in the IDE.

## Features

-   **Automatic Reorganization**: Moves projects from a single source directory into two destination directories.
-   **Intelligent Sorting**: Moves a predefined list of "special" projects to one folder, and all others to a default folder.
-   **IDE Configuration Update**: Automatically edits the `recentProjects.xml` file to prevent broken links in the IDE's welcome screen.
-   **Safe**: Creates a backup of your configuration file before making changes.

## How to Use

1.  **❗️ Important**: Close IntelliJ IDEA completely before running the script.
2.  **Configure**: Open the `organize_projects.sh` script and edit the variables in the `--- CONFIGURATION ---` section to match your system and needs.
    -   Set your IDE's configuration file path.
    -   Define your source and destination directories.
    -   List the projects you want to move to the "special" destination.
3.  **Run the Script**: Make the script executable and run it from your terminal.
    ```bash
    chmod +x organize_projects.sh
    ./organize_projects.sh
    ```
4.  **Relaunch IntelliJ**: Open your IDE. Your projects will now be in their new locations, and the "Recent Projects" list will work correctly.

## Disclaimer

This script directly modifies IDE configuration files. While it includes a backup mechanism, use it at your own risk. It has been tested on Linux only.
