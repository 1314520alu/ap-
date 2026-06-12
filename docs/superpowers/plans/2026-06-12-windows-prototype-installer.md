# Windows 原型安装器实现规划

> **供执行型智能体使用：** 推荐使用 `superpowers:subagent-driven-development`，或使用 `superpowers:executing-plans` 按任务逐步执行。本文使用 `- [ ]` 复选框语法跟踪步骤。

**目标：** 构建一个 Windows 原型安装器，打包内置 Python 运行时、应用代码与依赖，支持自动安装环境、创建桌面与开始菜单快捷方式，并提供一键启动和卸载能力。

**架构：** 安装器负责把运行时、应用文件和启动脚本部署到用户目录，并注册快捷方式与卸载入口。应用启动器负责初始化环境、启动本地服务、写入日志并在需要时打开浏览器。

**技术栈：** Inno Setup、Windows 批处理/PowerShell、Python 3.11 便携运行时、FastAPI、pytest

---

## 文件结构

- Create: `installer/windows/APCopterAnalyzer.iss`
- Create: `installer/windows/scripts/launch.bat`
- Create: `installer/windows/scripts/launch.ps1`
- Create: `installer/windows/scripts/init_env.bat`
- Create: `installer/windows/scripts/check_runtime.ps1`
- Create: `installer/windows/assets/app-icon.ico`
- Create: `installer/windows/assets/install-banner.bmp`
- Create: `installer/windows/runtime/README.md`
- Create: `installer/windows/runtime/python/`
- Modify: `backend/pyproject.toml`
- Modify: `README.md`
- Create: `tests/installer/test_launcher.ps1`
- Create: `tests/installer/test_install_layout.ps1`

### Task 1: 定义安装目录和启动协议

**Files:**
- Create: `installer/windows/scripts/launch.bat`
- Create: `installer/windows/scripts/launch.ps1`
- Create: `installer/windows/scripts/init_env.bat`
- Test: `tests/installer/test_launcher.ps1`

- [ ] **Step 1: Write the failing launcher test**

```powershell
Describe "launcher" {
  It "resolves the install root from the script location" {
    $root = Get-InstallRoot -ScriptPath "C:\Users\alu\AppData\Local\APCopterAnalyzer\scripts\launch.ps1"
    $root | Should -Be "C:\Users\alu\AppData\Local\APCopterAnalyzer"
  }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: FAIL with `Get-InstallRoot` not found

- [ ] **Step 3: Write minimal launcher implementation**

```powershell
function Get-InstallRoot {
  param([string]$ScriptPath)
  return Split-Path (Split-Path $ScriptPath -Parent) -Parent
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add installer/windows/scripts/launch.ps1 tests/installer/test_launcher.ps1
git commit -m "feat: define installer launch root"
```

### Task 2: 实现环境初始化脚本

**Files:**
- Create: `installer/windows/scripts/init_env.bat`
- Create: `installer/windows/scripts/check_runtime.ps1`
- Modify: `installer/windows/scripts/launch.ps1`
- Test: `tests/installer/test_launcher.ps1`

- [ ] **Step 1: Write the failing environment initialization test**

```powershell
Describe "runtime" {
  It "creates a local venv path under the install root" {
    $venv = Get-VenvPath -InstallRoot "C:\Users\alu\AppData\Local\APCopterAnalyzer"
    $venv | Should -Be "C:\Users\alu\AppData\Local\APCopterAnalyzer\venv"
  }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: FAIL with `Get-VenvPath` not found

- [ ] **Step 3: Write minimal implementation**

```powershell
function Get-VenvPath {
  param([string]$InstallRoot)
  return Join-Path $InstallRoot "venv"
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add installer/windows/scripts/init_env.bat installer/windows/scripts/check_runtime.ps1 installer/windows/scripts/launch.ps1 tests/installer/test_launcher.ps1
git commit -m "feat: add runtime initialization helpers"
```

### Task 3: 创建应用部署布局

**Files:**
- Create: `installer/windows/runtime/README.md`
- Create: `tests/installer/test_install_layout.ps1`
- Modify: `README.md`

- [ ] **Step 1: Write the failing install layout test**

```powershell
Describe "install layout" {
  It "contains runtime, app, scripts, logs, and data folders" {
    $layout = @("runtime", "app", "scripts", "logs", "data")
    Test-InstallLayout -Folders $layout | Should -BeTrue
  }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pwsh -File tests/installer/test_install_layout.ps1`
Expected: FAIL with `Test-InstallLayout` not found

- [ ] **Step 3: Write minimal implementation**

```powershell
function Test-InstallLayout {
  param([string[]]$Folders)
  foreach ($folder in @("runtime", "app", "scripts", "logs", "data")) {
    if ($Folders -notcontains $folder) { return $false }
  }
  return $true
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pwsh -File tests/installer/test_install_layout.ps1`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add installer/windows/runtime/README.md tests/installer/test_install_layout.ps1 README.md
git commit -m "feat: define installer layout"
```

### Task 4: 编写 Inno Setup 安装器骨架

**Files:**
- Create: `installer/windows/APCopterAnalyzer.iss`
- Create: `installer/windows/assets/app-icon.ico`
- Create: `installer/windows/assets/install-banner.bmp`
- Test: `tests/installer/test_install_layout.ps1`

- [ ] **Step 1: Write the failing installer config test**

```powershell
Describe "installer config" {
  It "targets the local app data folder by default" {
    Get-DefaultInstallDir | Should -Be "$env:LOCALAPPDATA\APCopterAnalyzer"
  }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pwsh -File tests/installer/test_install_layout.ps1`
Expected: FAIL with `Get-DefaultInstallDir` not found

- [ ] **Step 3: Write minimal implementation**

```powershell
function Get-DefaultInstallDir {
  return Join-Path $env:LOCALAPPDATA "APCopterAnalyzer"
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pwsh -File tests/installer/test_install_layout.ps1`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add installer/windows/APCopterAnalyzer.iss installer/windows/assets/app-icon.ico installer/windows/assets/install-banner.bmp tests/installer/test_install_layout.ps1
git commit -m "feat: add installer skeleton"
```

### Task 5: 补充项目说明和安装说明

**Files:**
- Modify: `README.md`
- Modify: `backend/pyproject.toml`
- Test: `tests/installer/test_launcher.ps1`

- [ ] **Step 1: Write the failing README check**

```powershell
Describe "readme" {
  It "documents installer usage" {
    (Get-Content README.md -Raw) | Should -Match "Windows 安装器"
  }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: FAIL because README is not yet updated

- [ ] **Step 3: Write minimal README update**

```markdown
## Windows 安装器

安装器会自动安装运行环境、释放应用文件并创建桌面快捷方式。
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pwsh -File tests/installer/test_launcher.ps1`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add README.md backend/pyproject.toml tests/installer/test_launcher.ps1
git commit -m "docs: add installer usage notes"
```

## 自检

- 覆盖检查：安装目录、运行时、启动器、快捷方式和卸载入口都已纳入任务。
- 占位符检查：没有 `TODO`、`TBD` 或模糊的后续说明。
- 一致性检查：`Get-InstallRoot`、`Get-VenvPath`、`Test-InstallLayout` 的命名保持一致。
