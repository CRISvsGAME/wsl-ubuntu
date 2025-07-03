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

    if (-Not "$Env:Distro") {
        Write-Host "Distro Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not "$Env:DistrosDir") {
        Write-Host "DistrosDir Variable Not Set in '$ConfigFile'"
        exit 1
    }

    if (-Not (Test-Path -Path "$Env:DistrosDir\$Env:Name" -PathType Container)) {
        mkdir "$Env:DistrosDir\$Env:Name"
    }

    $DistrosPath = Resolve-Path -Path "$Env:DistrosDir\$Env:Name"

    wsl --install "$Env:Distro" --location "$DistrosPath" --name "$Env:Name"
}
catch {
    Write-Host "Install Error: $($PsItem.Exception.Message)"
    exit 1
}
