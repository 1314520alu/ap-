# ArduPilot 飞行日志分析工具实现规划

> **供执行型智能体使用：** 推荐使用 `superpowers:subagent-driven-development`，或使用 `superpowers:executing-plans` 按任务逐步执行。本文使用 `- [ ]` 复选框语法跟踪步骤。

**目标：** 构建一个本地 Web 版 ArduPilot 飞行日志分析工具，支持导入 `.bin` 日志、提取关键元数据和事件、运行可解释的诊断规则，并通过交互式仪表盘和报告导出呈现分析结果。

**架构：** 系统由 Python 后端负责日志解析、时间序列标准化、事件提取、规则诊断和报告生成；前端由 React 负责上传、摘要展示、时间线联动和图表分析界面。

**技术栈：** Python 3.11+、FastAPI、Polars、pytest、React、TypeScript、Vite、ECharts、Vitest、Playwright

---

## 文件结构

- Create: `backend/pyproject.toml`
- Create: `backend/app/main.py`
- Create: `backend/app/api/routes/health.py`
- Create: `backend/app/api/routes/logs.py`
- Create: `backend/app/core/config.py`
- Create: `backend/app/models/session.py`
- Create: `backend/app/models/events.py`
- Create: `backend/app/models/findings.py`
- Create: `backend/app/services/parser.py`
- Create: `backend/app/services/normalizer.py`
- Create: `backend/app/services/event_extractor.py`
- Create: `backend/app/services/rule_engine.py`
- Create: `backend/app/services/report_builder.py`
- Create: `backend/tests/test_health.py`
- Create: `backend/tests/test_session_upload.py`
- Create: `backend/tests/test_event_extractor.py`
- Create: `backend/tests/test_rule_engine.py`
- Create: `frontend/package.json`
- Create: `frontend/tsconfig.json`
- Create: `frontend/vite.config.ts`
- Create: `frontend/src/main.tsx`
- Create: `frontend/src/App.tsx`
- Create: `frontend/src/pages/UploadPage.tsx`
- Create: `frontend/src/pages/DashboardPage.tsx`
- Create: `frontend/src/components/SummaryCards.tsx`
- Create: `frontend/src/components/FindingsList.tsx`
- Create: `frontend/src/components/TimelineChart.tsx`
- Create: `frontend/src/components/MetricsChartPanel.tsx`
- Create: `frontend/src/components/EventPanel.tsx`
- Create: `frontend/src/lib/api.ts`
- Create: `frontend/src/types.ts`
- Create: `frontend/src/styles.css`
- Create: `frontend/src/test/UploadPage.test.tsx`
- Create: `frontend/src/test/DashboardPage.test.tsx`
- Create: `README.md`

### 任务 1：搭建后端基础服务

**Files:**
- Create: `backend/pyproject.toml`
- Create: `backend/app/main.py`
- Create: `backend/app/api/routes/health.py`
- Create: `backend/app/core/config.py`
- Test: `backend/tests/test_health.py`

- [ ] **步骤 1：先写失败的健康检查测试**

```python
from fastapi.testclient import TestClient

from app.main import app


def test_health_endpoint_returns_ok():
    client = TestClient(app)
    response = client.get("/api/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_health.py -v`
Expected: 因 `app.main` 不存在或路由缺失而 FAIL

- [ ] **步骤 3：写最小可用后端应用和路由**

```python
# backend/app/main.py
from fastapi import FastAPI

from app.api.routes.health import router as health_router

app = FastAPI(title="ArduPilot Log Analyzer")
app.include_router(health_router, prefix="/api")
```

```python
# backend/app/api/routes/health.py
from fastapi import APIRouter

router = APIRouter()


@router.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_health.py -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/pyproject.toml backend/app backend/tests/test_health.py
git commit -m "feat: scaffold backend health service"
```

### 任务 2：实现日志上传与会话创建

**Files:**
- Create: `backend/app/api/routes/logs.py`
- Create: `backend/app/models/session.py`
- Modify: `backend/app/main.py`
- Test: `backend/tests/test_session_upload.py`

- [ ] **步骤 1：先写失败的上传测试**

```python
from fastapi.testclient import TestClient

from app.main import app


def test_upload_log_creates_session():
    client = TestClient(app)
    files = {"file": ("flight.bin", b"BIN-DATA", "application/octet-stream")}

    response = client.post("/api/logs/upload", files=files)

    assert response.status_code == 201
    body = response.json()
    assert body["file_name"] == "flight.bin"
    assert body["parse_status"] == "queued"
    assert "session_id" in body
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_session_upload.py -v`
Expected: 因 `404 Not Found` 而 FAIL

- [ ] **步骤 3：实现最小上传路由和会话模型**

```python
# backend/app/models/session.py
from pydantic import BaseModel


class LogSession(BaseModel):
    session_id: str
    file_name: str
    parse_status: str
```

```python
# backend/app/api/routes/logs.py
from uuid import uuid4

from fastapi import APIRouter, File, UploadFile, status

from app.models.session import LogSession

router = APIRouter(prefix="/logs", tags=["logs"])


@router.post("/upload", response_model=LogSession, status_code=status.HTTP_201_CREATED)
async def upload_log(file: UploadFile = File(...)) -> LogSession:
    return LogSession(
        session_id=str(uuid4()),
        file_name=file.filename or "unknown.bin",
        parse_status="queued",
    )
```

```python
# backend/app/main.py
from fastapi import FastAPI

from app.api.routes.health import router as health_router
from app.api.routes.logs import router as logs_router

app = FastAPI(title="ArduPilot Log Analyzer")
app.include_router(health_router, prefix="/api")
app.include_router(logs_router, prefix="/api")
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_session_upload.py -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/app/main.py backend/app/api/routes/logs.py backend/app/models/session.py backend/tests/test_session_upload.py
git commit -m "feat: add log upload session endpoint"
```

### 任务 3：建立标准化元数据与指标模型

**Files:**
- Create: `backend/app/services/parser.py`
- Create: `backend/app/services/normalizer.py`
- Modify: `backend/app/models/session.py`
- Test: `backend/tests/test_session_upload.py`

- [ ] **步骤 1：先写失败的标准化测试**

```python
from app.services.normalizer import normalize_log_payload


def test_normalize_log_payload_extracts_basic_metadata():
    parsed = {
        "meta": {"vehicle_type": "Copter", "firmware_version": "4.5.0"},
        "series": {"battery_voltage": [(0.0, 16.2), (1.0, 15.9)]},
    }

    normalized = normalize_log_payload(parsed)

    assert normalized["vehicle_type"] == "Copter"
    assert normalized["firmware_version"] == "4.5.0"
    assert normalized["series"]["battery_voltage"][1]["value"] == 15.9
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_session_upload.py::test_normalize_log_payload_extracts_basic_metadata -v`
Expected: 因缺少函数或导入失败而 FAIL

- [ ] **步骤 3：实现最小解析适配器和标准化逻辑**

```python
# backend/app/services/parser.py
def parse_bin_bytes(file_bytes: bytes) -> dict:
    return {
        "meta": {
            "vehicle_type": "Unknown",
            "firmware_version": "Unknown",
        },
        "series": {},
    }
```

```python
# backend/app/services/normalizer.py
def normalize_log_payload(parsed: dict) -> dict:
    normalized_series = {}

    for metric_name, points in parsed.get("series", {}).items():
        normalized_series[metric_name] = [
            {"time_s": time_s, "value": value}
            for time_s, value in points
        ]

    return {
        "vehicle_type": parsed.get("meta", {}).get("vehicle_type", "Unknown"),
        "firmware_version": parsed.get("meta", {}).get("firmware_version", "Unknown"),
        "series": normalized_series,
    }
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_session_upload.py::test_normalize_log_payload_extracts_basic_metadata -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/app/services/parser.py backend/app/services/normalizer.py backend/tests/test_session_upload.py
git commit -m "feat: add normalized log payload model"
```

### 任务 4：提取飞行事件时间线

**Files:**
- Create: `backend/app/models/events.py`
- Create: `backend/app/services/event_extractor.py`
- Test: `backend/tests/test_event_extractor.py`

- [ ] **步骤 1：先写失败的事件提取测试**

```python
from app.services.event_extractor import extract_events


def test_extract_events_returns_mode_and_failsafe_events():
    normalized = {
        "events": [
            {"time_s": 5.0, "type": "mode", "label": "LOITER"},
            {"time_s": 18.0, "type": "failsafe", "label": "BATTERY_FAILSAFE"},
        ]
    }

    events = extract_events(normalized)

    assert events[0].event_type == "mode"
    assert events[1].label == "BATTERY_FAILSAFE"
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_event_extractor.py -v`
Expected: 因导入失败而 FAIL

- [ ] **步骤 3：实现最小事件模型和提取逻辑**

```python
# backend/app/models/events.py
from pydantic import BaseModel


class FlightEvent(BaseModel):
    time_s: float
    event_type: str
    label: str
```

```python
# backend/app/services/event_extractor.py
from app.models.events import FlightEvent


def extract_events(normalized: dict) -> list[FlightEvent]:
    return [
        FlightEvent(
            time_s=item["time_s"],
            event_type=item["type"],
            label=item["label"],
        )
        for item in normalized.get("events", [])
    ]
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_event_extractor.py -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/app/models/events.py backend/app/services/event_extractor.py backend/tests/test_event_extractor.py
git commit -m "feat: add flight event extraction"
```

### 任务 5：实现第一版规则引擎

**Files:**
- Create: `backend/app/models/findings.py`
- Create: `backend/app/services/rule_engine.py`
- Test: `backend/tests/test_rule_engine.py`

- [ ] **步骤 1：先写失败的规则引擎测试**

```python
from app.services.rule_engine import run_rules


def test_run_rules_flags_battery_sag():
    normalized = {
        "series": {
            "battery_voltage": [
                {"time_s": 0.0, "value": 16.4},
                {"time_s": 10.0, "value": 13.8},
            ]
        }
    }

    findings = run_rules(normalized)

    assert len(findings) == 1
    assert findings[0].rule_id == "battery_sag"
    assert findings[0].severity == "warning"
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_rule_engine.py -v`
Expected: 因导入失败而 FAIL

- [ ] **步骤 3：实现最小发现模型和电池压降规则**

```python
# backend/app/models/findings.py
from pydantic import BaseModel


class Finding(BaseModel):
    rule_id: str
    severity: str
    title: str
    description: str
    start_time_s: float
    end_time_s: float
```

```python
# backend/app/services/rule_engine.py
from app.models.findings import Finding


def run_rules(normalized: dict) -> list[Finding]:
    voltage_points = normalized.get("series", {}).get("battery_voltage", [])
    if len(voltage_points) < 2:
        return []

    start = voltage_points[0]
    end = voltage_points[-1]
    if start["value"] - end["value"] >= 2.0:
        return [
            Finding(
                rule_id="battery_sag",
                severity="warning",
                title="Battery voltage sag detected",
                description="Voltage dropped by at least 2.0V during the analyzed window.",
                start_time_s=start["time_s"],
                end_time_s=end["time_s"],
            )
        ]

    return []
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_rule_engine.py -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/app/models/findings.py backend/app/services/rule_engine.py backend/tests/test_rule_engine.py
git commit -m "feat: add initial rule engine"
```

### 任务 6：生成分析报告

**Files:**
- Create: `backend/app/services/report_builder.py`
- Modify: `backend/tests/test_rule_engine.py`
- Test: `backend/tests/test_rule_engine.py`

- [ ] **步骤 1：先写失败的报告测试**

```python
from app.services.report_builder import build_markdown_report


def test_build_markdown_report_includes_findings():
    report = build_markdown_report(
        metadata={"vehicle_type": "Copter"},
        findings=[{"title": "Battery voltage sag detected", "severity": "warning"}],
    )

    assert "# Flight Report" in report
    assert "Copter" in report
    assert "Battery voltage sag detected" in report
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd backend; pytest tests/test_rule_engine.py::test_build_markdown_report_includes_findings -v`
Expected: 因导入失败而 FAIL

- [ ] **步骤 3：实现最小 Markdown 报告生成器**

```python
# backend/app/services/report_builder.py
def build_markdown_report(metadata: dict, findings: list[dict]) -> str:
    lines = [
        "# Flight Report",
        "",
        f"- Vehicle Type: {metadata.get('vehicle_type', 'Unknown')}",
        "",
        "## Findings",
    ]

    for finding in findings:
        lines.append(f"- [{finding['severity']}] {finding['title']}")

    return "\n".join(lines)
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd backend; pytest tests/test_rule_engine.py::test_build_markdown_report_includes_findings -v`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add backend/app/services/report_builder.py backend/tests/test_rule_engine.py
git commit -m "feat: add markdown report builder"
```

### 任务 7：搭建前端上传流程

**Files:**
- Create: `frontend/package.json`
- Create: `frontend/src/main.tsx`
- Create: `frontend/src/App.tsx`
- Create: `frontend/src/pages/UploadPage.tsx`
- Create: `frontend/src/lib/api.ts`
- Create: `frontend/src/test/UploadPage.test.tsx`

- [ ] **步骤 1：先写失败的上传页测试**

```tsx
import { render, screen } from "@testing-library/react";

import { UploadPage } from "../pages/UploadPage";

test("renders upload call to action", () => {
  render(<UploadPage />);

  expect(screen.getByText("Import ArduPilot Log")).toBeInTheDocument();
  expect(screen.getByText("Drop a .bin file to begin analysis")).toBeInTheDocument();
});
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd frontend; npm test -- UploadPage.test.tsx`
Expected: 因缺少组件或测试配置而 FAIL

- [ ] **步骤 3：实现最小上传页**

```tsx
// frontend/src/pages/UploadPage.tsx
export function UploadPage() {
  return (
    <section>
      <h1>Import ArduPilot Log</h1>
      <p>Drop a .bin file to begin analysis</p>
      <button type="button">Choose File</button>
    </section>
  );
}
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd frontend; npm test -- UploadPage.test.tsx`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add frontend/package.json frontend/src/main.tsx frontend/src/App.tsx frontend/src/pages/UploadPage.tsx frontend/src/test/UploadPage.test.tsx
git commit -m "feat: scaffold frontend upload flow"
```

### 任务 8：构建摘要区和发现列表

**Files:**
- Create: `frontend/src/pages/DashboardPage.tsx`
- Create: `frontend/src/components/SummaryCards.tsx`
- Create: `frontend/src/components/FindingsList.tsx`
- Create: `frontend/src/test/DashboardPage.test.tsx`

- [ ] **步骤 1：先写失败的仪表盘测试**

```tsx
import { render, screen } from "@testing-library/react";

import { DashboardPage } from "../pages/DashboardPage";

test("renders summary cards and findings", () => {
  render(
    <DashboardPage
      summary={{ flightStatus: "incident", topCause: "Battery sag" }}
      findings={[{ id: "1", title: "Battery voltage sag detected", severity: "warning" }]}
    />
  );

  expect(screen.getByText("incident")).toBeInTheDocument();
  expect(screen.getByText("Battery sag")).toBeInTheDocument();
  expect(screen.getByText("Battery voltage sag detected")).toBeInTheDocument();
});
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd frontend; npm test -- DashboardPage.test.tsx`
Expected: 因组件缺失而 FAIL

- [ ] **步骤 3：实现最小摘要组件和发现列表**

```tsx
// frontend/src/components/SummaryCards.tsx
type SummaryProps = {
  summary: {
    flightStatus: string;
    topCause: string;
  };
};

export function SummaryCards({ summary }: SummaryProps) {
  return (
    <section>
      <div>{summary.flightStatus}</div>
      <div>{summary.topCause}</div>
    </section>
  );
}
```

```tsx
// frontend/src/components/FindingsList.tsx
type Finding = {
  id: string;
  title: string;
  severity: string;
};

export function FindingsList({ findings }: { findings: Finding[] }) {
  return (
    <ul>
      {findings.map((finding) => (
        <li key={finding.id}>{finding.title}</li>
      ))}
    </ul>
  );
}
```

```tsx
// frontend/src/pages/DashboardPage.tsx
import { FindingsList } from "../components/FindingsList";
import { SummaryCards } from "../components/SummaryCards";

type DashboardProps = {
  summary: {
    flightStatus: string;
    topCause: string;
  };
  findings: {
    id: string;
    title: string;
    severity: string;
  }[];
};

export function DashboardPage({ summary, findings }: DashboardProps) {
  return (
    <main>
      <SummaryCards summary={summary} />
      <FindingsList findings={findings} />
    </main>
  );
}
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd frontend; npm test -- DashboardPage.test.tsx`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add frontend/src/pages/DashboardPage.tsx frontend/src/components/SummaryCards.tsx frontend/src/components/FindingsList.tsx frontend/src/test/DashboardPage.test.tsx
git commit -m "feat: add dashboard summary and findings list"
```

### 任务 9：加入时间线和图表面板

**Files:**
- Create: `frontend/src/components/TimelineChart.tsx`
- Create: `frontend/src/components/MetricsChartPanel.tsx`
- Create: `frontend/src/components/EventPanel.tsx`
- Modify: `frontend/src/pages/DashboardPage.tsx`
- Test: `frontend/src/test/DashboardPage.test.tsx`

- [ ] **步骤 1：先写失败的时间线测试**

```tsx
import { render, screen } from "@testing-library/react";

import { DashboardPage } from "../pages/DashboardPage";

test("renders timeline and metrics sections", () => {
  render(
    <DashboardPage
      summary={{ flightStatus: "warning", topCause: "GPS degradation" }}
      findings={[]}
    />
  );

  expect(screen.getByText("Timeline")).toBeInTheDocument();
  expect(screen.getByText("Metrics")).toBeInTheDocument();
});
```

- [ ] **步骤 2：运行测试，确认它先失败**

Run: `cd frontend; npm test -- DashboardPage.test.tsx`
Expected: 因标签尚未渲染而 FAIL

- [ ] **步骤 3：实现最小时间线、图表和事件面板**

```tsx
// frontend/src/components/TimelineChart.tsx
export function TimelineChart() {
  return (
    <section>
      <h2>Timeline</h2>
    </section>
  );
}
```

```tsx
// frontend/src/components/MetricsChartPanel.tsx
export function MetricsChartPanel() {
  return (
    <section>
      <h2>Metrics</h2>
    </section>
  );
}
```

```tsx
// frontend/src/components/EventPanel.tsx
export function EventPanel() {
  return (
    <aside>
      <h2>Events</h2>
    </aside>
  );
}
```

```tsx
// frontend/src/pages/DashboardPage.tsx
import { EventPanel } from "../components/EventPanel";
import { FindingsList } from "../components/FindingsList";
import { MetricsChartPanel } from "../components/MetricsChartPanel";
import { SummaryCards } from "../components/SummaryCards";
import { TimelineChart } from "../components/TimelineChart";

type DashboardProps = {
  summary: {
    flightStatus: string;
    topCause: string;
  };
  findings: {
    id: string;
    title: string;
    severity: string;
  }[];
};

export function DashboardPage({ summary, findings }: DashboardProps) {
  return (
    <main>
      <SummaryCards summary={summary} />
      <FindingsList findings={findings} />
      <TimelineChart />
      <MetricsChartPanel />
      <EventPanel />
    </main>
  );
}
```

- [ ] **步骤 4：再次运行测试，确认通过**

Run: `cd frontend; npm test -- DashboardPage.test.tsx`
Expected: PASS

- [ ] **步骤 5：提交代码**

```bash
git add frontend/src/components/TimelineChart.tsx frontend/src/components/MetricsChartPanel.tsx frontend/src/components/EventPanel.tsx frontend/src/pages/DashboardPage.tsx frontend/src/test/DashboardPage.test.tsx
git commit -m "feat: add dashboard timeline and metrics panels"
```

### 任务 10：补充本地开发说明

**Files:**
- Create: `README.md`

- [ ] **步骤 1：先定义失败条件**

```text
Requirement:
- README 必须说明后端启动方式
- README 必须说明前端启动方式
- README 必须说明测试命令
```

- [ ] **步骤 2：手动检查，确认当前不满足**

Run: `rg "backend|frontend|test" README.md`
Expected: 因 `README.md` 不存在而 FAIL

- [ ] **步骤 3：编写最小项目 README**

```markdown
# ArduPilot Log Analyzer

## Backend

```bash
cd backend
uvicorn app.main:app --reload
```

## Frontend

```bash
cd frontend
npm install
npm run dev
```

## Tests

```bash
cd backend
pytest -v

cd ../frontend
npm test
```
```

- [ ] **步骤 4：再次检查，确认通过**

Run: `rg "Backend|Frontend|Tests" README.md`
Expected: PASS，并打印 3 个章节标题

- [ ] **步骤 5：提交代码**

```bash
git add README.md
git commit -m "docs: add developer setup guide"
```

## 自检

- 需求覆盖：规划已覆盖后端导入、标准化、事件提取、规则引擎、报告输出、前端上传、摘要展示、时间线图表和开发文档。
- 占位符检查：正文中没有 `TODO`、`TBD` 或“后续再补”的占位描述。
- 命名一致性：`Finding`、`FlightEvent`、`LogSession` 以及前端 props 命名在相关任务中保持一致。
