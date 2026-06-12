# AP Copter Analyzer

面向 ArduPilot Copter 的 PID 与振动分析工具，目标是把专业日志分析能力和可执行的调参建议结合起来。

当前仓库处于早期骨架阶段，已经具备：

- Python 后端工程结构
- 健康检查接口
- 日志上传会话接口
- 基础自动化测试

## 后端开发

```bash
cd backend
python -m pip install -e .[dev]
uvicorn app.main:app --reload
```

启动后可以访问：

- `http://127.0.0.1:8000/api/health`

## 测试

```bash
cd backend
pytest -v
```

## 当前接口

### `GET /api/health`

返回服务健康状态：

```json
{"status":"ok"}
```

### `POST /api/logs/upload`

上传一个日志文件并创建分析会话。

返回示例：

```json
{
  "session_id": "generated-uuid",
  "file_name": "flight.bin",
  "parse_status": "queued",
  "vehicle_type": "Copter"
}
```

## Windows 安装器

安装器原型位于 `installer/windows/install.ps1`。它会自动安装运行环境、部署应用文件，并创建桌面和开始菜单快捷方式。

如果本机已经安装 Inno Setup 6，还可以执行下面的命令生成正式安装包：

```powershell
powershell -ExecutionPolicy Bypass -File .\installer\windows\build-installer.ps1
```
