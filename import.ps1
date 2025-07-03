try {
    $ConfigFile = Join-Path -Path "$PSScriptRoot" -ChildPath "config.ps1"

    if (-Not (Test-Path -Path "$ConfigFile" -PathType Leaf)) {
        Write-Host "Config File Not Found in '$ConfigFile'"
        exit 1
    }

    . "$ConfigFile"

    if (-Not "$Env:Name") {
        Write-Host "Distro Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not "$Env:BackupsDir") {
        Write-Host "BackupsDir Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not "$Env:DistrosDir") {
        Write-Host "DistrosDir Variable Not Set in '$ConfigFile'"
        exit 1
    }

    $BackupsPath = Resolve-Path -Path "$Env:BackupsDir"
    $Pattern = "$Env:Name-*.tar"
    $Backups = Get-ChildItem -Path "$BackupsPath" -Filter $Pattern | Sort-Object Name

    if ($Backups.Count -eq 0) {
        Write-Host "No Backups Found in '$BackupsPath' Matching '$Pattern'"
        exit 1
    }

    Write-Host "Available Backups:"

    for ($i = 0; $i -lt $Backups.Count; $i++) {
        $BackupName = $Backups[$i].Name
        $BackupDate = $Backups[$i].LastWriteTime.ToString("dd/MM/yyyy HH:mm:ss")
        Write-Host "$($i + 1)) Name: $BackupName - Date: $BackupDate"
    }

    Write-Host "C) Cancel"

    $Selection = Read-Host "Enter The Number of The Backup to Import"

    if ($Selection -match "^[cC]$") {
        Write-Host "Import Cancelled"
        exit 0
    }

    if ($Selection -notmatch "^\d+$" -or [int]$Selection -lt 1 -or [int]$Selection -gt $Backups.Count) {
        Write-Host "Invalid Selection"
        exit 1
    }

    $BackupsFile = $Backups[$Selection - 1].FullName

    if (-Not (Test-Path -Path "$Env:DistrosDir\$Env:Name" -PathType Container)) {
        mkdir "$Env:DistrosDir\$Env:Name"
    }

    $DistrosPath = Resolve-Path -Path "$Env:DistrosDir\$Env:Name"

    wsl --unregister "$Env:Name"
    wsl --import "$Env:Name" "$DistrosPath" "$BackupsFile"

    Write-Host "Distro '$Env:Name' Imported to '$DistrosPath'"
}
catch {
    Write-Host "Export Error: $($PsItem.Exception.Message)"
    exit 1
}
