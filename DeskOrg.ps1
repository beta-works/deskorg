Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Path to Desktop
$desktopPath = [Environment]::GetFolderPath("Desktop")

# Define folder names and extensions
$types = @{
    "Documents" = @("*.doc", "*.docx", "*.pdf", "*.txt", "*.xls", "*.xlsx", "*.ppt", "*.pptx")
    "Images"    = @("*.jpg", "*.jpeg", "*.png", "*.gif", "*.bmp", "*.svg", "*.tif", "*.tiff")
    "Shortcuts" = @("*.lnk")
    "Videos"    = @("*.mp4", "*.avi", "*.mov", "*.mkv", "*.wmv")
    "Audio"     = @("*.mp3", "*.wav", "*.aac", "*.flac", "*.ogg")
    "Archives"  = @("*.zip", "*.rar", "*.7z", "*.tar", "*.gz")
    "Apps"      = @("*.exe", "*.msi")
    "Scripts"   = @("*.ps1", "*.bat", "*.sh", "*.py", "*.js")
    "Others"    = @()
}

# Create folders if they don't exist
foreach ($type in $types.Keys) {
    $folder = Join-Path $desktopPath $type
    if (!(Test-Path $folder)) {
        New-Item -ItemType Directory -Path $folder | Out-Null
    }
}

# Function to move a file to its appropriate folder based on extension
function Move-FileToFolder($file) {
    # Skip if file is hidden or system (to avoid system icons)
    if ($file.Attributes -band [IO.FileAttributes]::Hidden -or $file.Attributes -band [IO.FileAttributes]::System) {
        return
    }

    $moved = $false
    foreach ($type in $types.Keys) {
        foreach ($pattern in $types[$type]) {
            if ($file.Name -like $pattern) {
                $destination = Join-Path $desktopPath $type
                try {
                    Move-Item -Path $file.FullName -Destination $destination -Force
                    $moved = $true
                    break
                } catch {
                    # Handle errors silently
                }
            }
        }
        if ($moved) { break }
    }
    if (-not $moved) {
        $othersFolder = Join-Path $desktopPath "Others"
        try {
            Move-Item -Path $file.FullName -Destination $othersFolder -Force
        } catch {}
    }
}

# Function to organize all current desktop files (non-folders, non-hidden/system)
function Organize-DesktopNow {
    # Get all files on Desktop that are not hidden or system and not directories
    $files = Get-ChildItem -Path $desktopPath -File | Where-Object {
        -not ($_.Attributes -band [IO.FileAttributes]::Hidden) -and
        -not ($_.Attributes -band [IO.FileAttributes]::System)
    }

    foreach ($file in $files) {
        Move-FileToFolder $file
    }

    [System.Windows.Forms.MessageBox]::Show("Desktop icons organized successfully.", "Desktop Organizer") | Out-Null
}

# Setup FileSystemWatcher (disabled initially)
$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $desktopPath
$watcher.Filter = '*.*'
$watcher.IncludeSubdirectories = $false
$watcher.EnableRaisingEvents = $false

# Event handler for created files (auto organize)
$action = {
    Start-Sleep -Milliseconds 500
    $file = Get-Item $Event.SourceEventArgs.FullPath -ErrorAction SilentlyContinue
    if ($file -and -not $file.PSIsContainer) {
        Move-FileToFolder $file
    }
}

# Register the event handler, but watcher disabled for now
$registeredEvent = Register-ObjectEvent $watcher Created -Action $action

# Create NotifyIcon (tray icon)
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Icon = [System.Drawing.SystemIcons]::Application
$notifyIcon.Text = "Desktop Organizer - Stopped"
$notifyIcon.Visible = $true

# Create context menu for tray icon
$menu = New-Object System.Windows.Forms.ContextMenu

# Menu items
$startMenuItem = New-Object System.Windows.Forms.MenuItem "Start Watching"
$stopMenuItem = New-Object System.Windows.Forms.MenuItem "Stop Watching"
$organizeMenuItem = New-Object System.Windows.Forms.MenuItem "Organize Now"
$exitMenuItem = New-Object System.Windows.Forms.MenuItem "Exit"

# Initial state: stop disabled
$stopMenuItem.Enabled = $false

# Add menu items to context menu
$menu.MenuItems.Add($startMenuItem) | Out-Null
$menu.MenuItems.Add($stopMenuItem) | Out-Null
$menu.MenuItems.Add($organizeMenuItem) | Out-Null
$menu.MenuItems.Add("-") | Out-Null  # separator
$menu.MenuItems.Add($exitMenuItem) | Out-Null

$notifyIcon.ContextMenu = $menu

# Define event handlers for menu clicks

# Start Watching
$startMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $true
    $notifyIcon.Text = "Desktop Organizer - Watching"
    $startMenuItem.Enabled = $false
    $stopMenuItem.Enabled = $true
})

# Stop Watching
$stopMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $false
    $notifyIcon.Text = "Desktop Organizer - Stopped"
    $startMenuItem.Enabled = $true
    $stopMenuItem.Enabled = $false
})

# Organize Now
$organizeMenuItem.add_Click({
    # Run organizing function
    Organize-DesktopNow
})

# Exit
$exitMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $false
    Unregister-Event -SourceIdentifier $registeredEvent.Name -ErrorAction SilentlyContinue
    $notifyIcon.Visible = $false
    [System.Windows.Forms.Application]::Exit()
})

# Run message loop to keep script alive
[System.Windows.Forms.Application]::Run()
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Path to Desktop
$desktopPath = [Environment]::GetFolderPath("Desktop")

# Define folder names and extensions
$types = @{
    "Documents" = @("*.doc", "*.docx", "*.pdf", "*.txt", "*.xls", "*.xlsx", "*.ppt", "*.pptx")
    "Images"    = @("*.jpg", "*.jpeg", "*.png", "*.gif", "*.bmp", "*.svg", "*.tif", "*.tiff")
    "Shortcuts" = @("*.lnk")
    "Videos"    = @("*.mp4", "*.avi", "*.mov", "*.mkv", "*.wmv")
    "Audio"     = @("*.mp3", "*.wav", "*.aac", "*.flac", "*.ogg")
    "Archives"  = @("*.zip", "*.rar", "*.7z", "*.tar", "*.gz")
    "Apps"      = @("*.exe", "*.msi")
    "Scripts"   = @("*.ps1", "*.bat", "*.sh", "*.py", "*.js")
    "Others"    = @()
}

# Create folders if they don't exist
foreach ($type in $types.Keys) {
    $folder = Join-Path $desktopPath $type
    if (!(Test-Path $folder)) {
        New-Item -ItemType Directory -Path $folder | Out-Null
    }
}

# Function to move a file to its appropriate folder based on extension
function Move-FileToFolder($file) {
    # Skip if file is hidden or system (to avoid system icons)
    if ($file.Attributes -band [IO.FileAttributes]::Hidden -or $file.Attributes -band [IO.FileAttributes]::System) {
        return
    }

    $moved = $false
    foreach ($type in $types.Keys) {
        foreach ($pattern in $types[$type]) {
            if ($file.Name -like $pattern) {
                $destination = Join-Path $desktopPath $type
                try {
                    Move-Item -Path $file.FullName -Destination $destination -Force
                    $moved = $true
                    break
                } catch {
                    # Handle errors silently
                }
            }
        }
        if ($moved) { break }
    }
    if (-not $moved) {
        $othersFolder = Join-Path $desktopPath "Others"
        try {
            Move-Item -Path $file.FullName -Destination $othersFolder -Force
        } catch {}
    }
}

# Function to organize all current desktop files (non-folders, non-hidden/system)
function Organize-DesktopNow {
    # Get all files on Desktop that are not hidden or system and not directories
    $files = Get-ChildItem -Path $desktopPath -File | Where-Object {
        -not ($_.Attributes -band [IO.FileAttributes]::Hidden) -and
        -not ($_.Attributes -band [IO.FileAttributes]::System)
    }

    foreach ($file in $files) {
        Move-FileToFolder $file
    }

    [System.Windows.Forms.MessageBox]::Show("Desktop icons organized successfully.", "Desktop Organizer") | Out-Null
}

# Setup FileSystemWatcher (disabled initially)
$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $desktopPath
$watcher.Filter = '*.*'
$watcher.IncludeSubdirectories = $false
$watcher.EnableRaisingEvents = $false

# Event handler for created files (auto organize)
$action = {
    Start-Sleep -Milliseconds 500
    $file = Get-Item $Event.SourceEventArgs.FullPath -ErrorAction SilentlyContinue
    if ($file -and -not $file.PSIsContainer) {
        Move-FileToFolder $file
    }
}

# Register the event handler, but watcher disabled for now
$registeredEvent = Register-ObjectEvent $watcher Created -Action $action

# Create NotifyIcon (tray icon)
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Icon = [System.Drawing.SystemIcons]::Application
$notifyIcon.Text = "Desktop Organizer - Stopped"
$notifyIcon.Visible = $true

# Create context menu for tray icon
$menu = New-Object System.Windows.Forms.ContextMenu

# Menu items
$startMenuItem = New-Object System.Windows.Forms.MenuItem "Start Watching"
$stopMenuItem = New-Object System.Windows.Forms.MenuItem "Stop Watching"
$organizeMenuItem = New-Object System.Windows.Forms.MenuItem "Organize Now"
$exitMenuItem = New-Object System.Windows.Forms.MenuItem "Exit"

# Initial state: stop disabled
$stopMenuItem.Enabled = $false

# Add menu items to context menu
$menu.MenuItems.Add($startMenuItem) | Out-Null
$menu.MenuItems.Add($stopMenuItem) | Out-Null
$menu.MenuItems.Add($organizeMenuItem) | Out-Null
$menu.MenuItems.Add("-") | Out-Null  # separator
$menu.MenuItems.Add($exitMenuItem) | Out-Null

$notifyIcon.ContextMenu = $menu

# Define event handlers for menu clicks

# Start Watching
$startMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $true
    $notifyIcon.Text = "Desktop Organizer - Watching"
    $startMenuItem.Enabled = $false
    $stopMenuItem.Enabled = $true
})

# Stop Watching
$stopMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $false
    $notifyIcon.Text = "Desktop Organizer - Stopped"
    $startMenuItem.Enabled = $true
    $stopMenuItem.Enabled = $false
})

# Organize Now
$organizeMenuItem.add_Click({
    # Run organizing function
    Organize-DesktopNow
})

# Exit
$exitMenuItem.add_Click({
    $watcher.EnableRaisingEvents = $false
    Unregister-Event -SourceIdentifier $registeredEvent.Name -ErrorAction SilentlyContinue
    $notifyIcon.Visible = $false
    [System.Windows.Forms.Application]::Exit()
})

# Run message loop to keep script alive
[System.Windows.Forms.Application]::Run()
