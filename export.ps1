try {
    $ConfigFile = Join-Path -Path "$PSScriptRoot" -ChildPath "config.ps1"

    if (-Not (Test-Path -Path "$ConfigFile" -PathType Leaf)) {
        Write-Host "Config File Not Found in '$ConfigFile'"
        exit 1
    }

    . "$ConfigFile"

    if (-Not "$Env:Name") {
        Write-Host "Name Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not "$Env:BackupsDir") {
        Write-Host "BackupsDir Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not (Test-Path -Path "$Env:BackupsDir" -PathType Container)) {
        mkdir "$Env:BackupsDir"
    }

    $BackupsPath = Resolve-Path -Path "$Env:BackupsDir"
    $BackupsFile = Join-Path -Path "$BackupsPath" -ChildPath "$Env:Name.tar"

    wsl --terminate "$Env:Name"
    wsl --export "$Env:Name" "$BackupsFile"

    $FileInfo = Get-Item -Path "$BackupsFile"
    $Creation = $FileInfo.LastWriteTime.ToString("yyyyMMddHHmmss")
    $TimeFile = Join-Path -Path "$BackupsPath" -ChildPath "$Env:Name-$Creation.tar"
    Rename-Item -Path "$BackupsFile" -NewName "$TimeFile"

    Write-Host "Distro '$Env:Name' Exported to '$TimeFile'"
}
catch {
    Write-Host "Export Error: $($PsItem.Exception.Message)"
    exit 1
}
