Describe "installer config" {
    It "contains the inno setup script" {
        (Test-Path "installer/windows/APCopterAnalyzer.iss") | Should Be $true
    }

    It "contains the installer build script" {
        (Test-Path "installer/windows/build-installer.ps1") | Should Be $true
    }
}
