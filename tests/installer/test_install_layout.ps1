Describe "install layout" {
    It "has the required installer files" {
        (Test-Path "installer/windows/install.ps1") | Should Be $true
        (Test-Path "installer/windows/scripts/launch.ps1") | Should Be $true
        (Test-Path "installer/windows/scripts/launch.bat") | Should Be $true
        (Test-Path "installer/windows/scripts/init_env.bat") | Should Be $true
    }
}
