# 澆水 Agent v0 - 硬編碼參考實現

## 🎯 版本簡介

**v0** 是澆水系統的 **硬編碼參考實現**。

它采用傳統的 `if/else` 規則邏輯，用於演示和對比 **v1 Agent-First 設計** 的優勢。

### 👉 重要提示
> ⚠️ **v0 是過時設計**，新開發應使用 [v1 版本](../v1/README.md)
>
> v0 保留作為**參考實現**，幫助理解硬編碼 vs Agent-First 的區別

---

## 📂 文件結構

```
v0/
├── 🤖 watering_agent.py      # 決策代理（硬編碼邏輯）
├── 📡 sensor.py              # 傳感器模擬器
├── 🧪 test_sensor.py         # 傳感器測試
├── 🚀 main.py                # 演示程式
└── 📖 README.md              # 本檔案
```

---

## 📝 文件詳解

### 1️⃣ `watering_agent.py` - 決策邏輯

**決策規則**（硬編碼）：

```python
should_water = humidity == 0  # ← 只有濕度=0 時才澆水

# 其他所有情況都不澆水：
# - 濕度 = 1%  → 不澆水 ✗
# - 濕度 = 50% → 不澆水 ✗
# - 濕度 = 99% → 不澇水 ✗
```

**問題**：
- 🔴 過於簡化，不符合現實
- 🔴 無法應對複雜場景（如高溫無雨）
- 🔴 擴展困難（改規則需要改代碼）

**核心類**：

```python
class WateringAgent:
    def __init__(self, sensor=None):
        self.sensor = sensor or MockSensor()
        self.decision_history = []

    def make_decision(self) -> dict:
        """根據濕度做決策"""
        humidity = self.sensor.read()["humidity"]
        should_water = humidity == 0  # ← 硬編碼規則
        return {
            "timestamp": ...,
            "humidity": humidity,
            "should_water": should_water,
            "reasoning": "...",
            "version": "v0"
        }

    def get_history(self) -> list:
        """獲取決策歷史"""
        return self.decision_history
```

---

### 2️⃣ `sensor.py` - 傳感器模擬

#### `MoistureSensor` - 隨機濕度

```python
class MoistureSensor:
    def __init__(self, min_humidity=0, max_humidity=100):
        pass

    def read(self) -> dict:
        # 返回隨機濕度 (0-100%)
        return {
            "humidity": random.uniform(...),
            "timestamp": "...",
            "unit": "%"
        }
```

**用途**：模擬真實傳感器的隨機波動

#### `MockSensor` - 固定濕度

```python
class MockSensor:
    def __init__(self, humidity=0):
        self.humidity = humidity  # 固定值

    def read(self) -> dict:
        # 總是返回同一個濕度
        return {
            "humidity": self.humidity,  # 固定
            "timestamp": "...",
            "unit": "%"
        }
```

**用途**：測試時設置固定值，驗證決策邏輯

---

### 3️⃣ `test_sensor.py` - 傳感器測試

```python
# 測試 MoistureSensor 的隨機性
# 測試 MockSensor 的固定值
```

快速測試：
```bash
python test_sensor.py
```

---

### 4️⃣ `main.py` - 演示程式

運行 v0 的完整演示：

```python
def demo_v0():
    """演示 v0 版本的澆水邏輯"""
    # 場景 1: 濕度 = 0（應該澆水 ✓）
    agent1 = WateringAgent(sensor=MockSensor(humidity=0))
    decision1 = agent1.make_decision()
    agent1.display_decision(decision1)

    # 場景 2: 濕度 = 50%（不應該澆水 ✗）
    agent2 = WateringAgent(sensor=MockSensor(humidity=50))
    decision2 = agent2.make_decision()
    agent2.display_decision(decision2)

    # ... 更多場景測試
```

---

## 🚀 運行 v0

### 環境要求

```bash
# Python 3.8+（無外部依賴）
python --version
```

### 快速開始

#### 方式 1：完整演示
```bash
python main.py
```

**輸出示例**：
```
🌱 澆水代理 v0 版本演示
規則：濕度 = 0 → 澆水 | 濕度 ≠ 0 → 不澆水

📍 場景 1: 濕度 = 0
==================================================
⏰ 時間: 2026-07-02T09:34:00.123456
💧 濕度: 0%
🚰 決策: 澆水 ✓
💭 理由: 土壤濕度為 0，需要澆水
==================================================

📍 場景 2: 濕度 = 50%
==================================================
⏰ 時間: 2026-07-02T09:34:00.234567
💧 濕度: 50%
🚰 決策: 不澆水 ✗
💭 理由: 土壤濕度為 50%，暫不需要澆水
==================================================

... (更多場景)
```

#### 方式 2：測試傳感器
```bash
python test_sensor.py
```

#### 方式 3：在代碼中使用
```python
from watering_agent import WateringAgent
from sensor import MockSensor

# 創建代理
agent = WateringAgent(sensor=MockSensor(humidity=25))

# 做決策
decision = agent.make_decision()

# 查看結果
print(decision)
# {
#   "timestamp": "...",
#   "humidity": 25,
#   "should_water": False,
#   "reasoning": "土壤濕度為 25%，暫不需要澆水",
#   "version": "v0"
# }
```

---

## 🔴 v0 的限制

### 決策過於簡單

| 場景 | v0 決策 | 實際應該 |
|------|--------|--------|
| 濕度 10%，無雨 | ✗ 不澆水 | ✓ 應澆水 |
| 濕度 40%，明天大雨 | ✗ 不澇水 | ✓ 應不澇水 |
| 濕度 50%，高溫 35°C | ✗ 不澆水 | ✓ 應澆水 |
| 濕度 80%，風速大 | ✗ 不澆水 | ✓ 應不澆水 |

### 無法應對邊界情況

- ❌ 無天氣預報支持
- ❌ 無溫度考慮
- ❌ 無風速影響
- ❌ 無濕度等級評估

### 擴展困難

新規則 = 修改代碼 + 單元測試 + 部署

```python
# 如果要加入溫度邏輯，需要修改這裡
if humidity == 0:
    should_water = True
elif temperature > 30 and humidity < 40:  # ← 新加的規則
    should_water = True
else:
    should_water = False
```

---

## 🟢 v1 的優勢（對比）

### v1 使用 LLM 推理

```
輸入：土壤濕度 + 6小時天氣預報
→ 給 Gemini LLM
→ LLM 靈活推理
→ 輸出決策

// 不需要修改代碼！
// 只需改提示詞
```

### 比較表

| 維度 | v0（硬編碼） | v1（Agent-First） |
|------|-------------|-------------------|
| **決策方式** | if/else 規則 | LLM 推理 |
| **邊界情況** | 預先考慮的 | 模型靈活應對 |
| **擴展方式** | 改代碼 | 改提示詞 |
| **決策品質** | 有限 | 隨著提示詞改進而進化 |
| **開發成本** | 低（開始） | 高（開始） |
| **維護成本** | 高（後期） | 低（後期） |
| **適應性** | 低 | 高 |

詳見：[../agent%20first設計理念.md](../agent%20first設計理念.md)

---

## 📚 v0 的教育價值

### 為什麼保留 v0？

1. **學習對比** - 理解硬編碼 vs 智能推理的區別
2. **基準測試** - 有簡單的邏輯可以測試
3. **演示代碼架構** - 類結構、傳感器設計模式
4. **入門友好** - 新手可以輕鬆理解

### 適用場景

- 📚 **教學**：解釋澆水邏輯的基礎
- 🧪 **測試**：驗證代碼架構是否可行
- 📊 **對比**：演示 v1 的優勢
- 🎓 **學習**：Python 類設計、模擬器模式

---

## 🔄 從 v0 升級到 v1

### 代碼遷移

v1 保持了 v0 的文件結構，但替換了決策邏輯：

**v0**：
```python
# watering_agent.py
should_water = humidity == 0  # ← 硬編碼
```

**v1**：
```python
# prompts.py（提示詞定義）
SYSTEM_PROMPT = """你是澆水決策助手...
- 濕度 < 30%：傾向澆水
- 濕度 30-70%：綜合判斷
- 濕度 > 70%：不澆水
"""

# water_agent.py（LLM 調用）
class WaterAgent:
    def decide(self, humidity, weather_6h):
        # 調用 Gemini API
        response = self.client.interactions.create(
            model="gemini-3.5-flash",
            input=get_user_prompt(humidity, weather_6h)
        )
        return parse_response(response)
```

### 遷移清單

| 步驟 | v0 | v1 |
|------|----|----|
| **Phase 1** | ✅ 環境配置 | ✅ 重用環境 |
| **Phase 2** | ❌ 無提示詞 | ✅ 新增提示詞 |
| **Phase 3** | ✅ WateringAgent | 🔄 WaterAgent（改進） |
| **Phase 4** | ✅ main.py | 🔄 main.py（調整） |

---

## 🧪 測試場景

v0 的 4 個測試場景：

```
場景 1: 濕度 = 0%
  預期: 澆水 ✓
  v0 結果: ✓ 正確

場景 2: 濕度 = 50%
  預期: 不澇水 ✗
  v0 結果: ✓ 正確（但原因簡化）

場景 3: 濕度 = 25%
  預期: 應澆水 ✓（低濕度）
  v0 結果: ✗ 錯誤（因為濕度≠0）

場景 4: 濕度 = 100%
  預期: 不澆水 ✗
  v0 結果: ✓ 正確
```

---

## 🚀 後續行動

### 如果你是新手

1. **先運行 v0**
   ```bash
   python main.py
   ```
   理解澆水決策的基本邏輯

2. **檢查傳感器**
   ```bash
   python test_sensor.py
   ```
   驗證傳感器實現

3. **研究代碼**
   閱讀 watering_agent.py，理解類設計

### 如果你要開發新功能

1. **使用 v1**（[../v1/README.md](../v1/README.md)）
   - v1 支持天氣預報、溫度、風速等
   - v1 采用 LLM 推理，更聰明

2. **參考 v0**
   - 傳感器設計模式
   - 決策歷史記錄方式
   - 類結構設計

---

## 📊 代碼量對比

| 維度 | v0 | v1 |
|------|----|----|
| **決策邏輯** | 5 行代碼 | 提示詞 + LLM API 調用 |
| **傳感器模擬** | 60 行代碼 | 60 行代碼（相同） |
| **複雜度** | 低 | 中 |
| **可維護性** | 低 | 高 |
| **可擴展性** | 低 | 高 |

---

## ✨ 總結

### v0 是什麼？

v0 是澆水系統的**硬編碼參考實現**，用於演示和學習。

### v0 的優點？

- ✅ 簡單易懂
- ✅ 無外部依賴
- ✅ 快速開發
- ✅ 低計算成本

### v0 的缺點？

- ❌ 決策過於簡化
- ❌ 無法應對複雜場景
- ❌ 擴展困難
- ❌ 長期維護成本高

### 應該用 v0 嗎？

- ✅ **用於**：學習、測試、對比
- ❌ **不用於**：實際生產環境、新功能開發

### 應該用 v1 嗎？

- ✅ **用於**：實際應用、生產環境、未來開發

---

## 📖 相關資源

| 文檔 | 用途 |
|------|------|
| `../readme.md` | v0 vs v1 完整對比 |
| `../v1/README.md` | v1 快速開始指南 |
| `../CLAUDE.md` | 開發環境與指南 |
| `../開發計劃.md` | 完整 5-Phase 計劃 |
| `../agent%20first設計理念.md` | 設計理念說明 |

---

**版本**：v0 (硬編碼參考實現)
**狀態**：⚠️ 過時設計（保留參考用）
**推薦**：升級到 [v1 版本](../v1/README.md)
**最後更新**：2026-07-02
