# 澆水 Agent v1 - Phase 1-2（基礎環境 & 提示詞設計）

## 🎯 版本簡介

**v1** 是澆水系統的 **Agent-First 設計版本**，完全基於 LLM 推理而非硬編碼規則。

本目錄包含 **Phase 1-2** 的完整實現：
- ✅ **Phase 1**：基礎環境 & 模擬數據生成
- ✅ **Phase 2**：LLM 提示詞設計與驗證

---

## 📂 文件結構

```
v1/
├── 📊 data_generator.py      # Phase 1: 模擬數據生成器
├── 🤖 prompts.py             # Phase 2: LLM 提示詞模板
├── 🧪 test_prompts.py        # Phase 2: 提示詞測試
└── 📖 README.md              # 本檔案
```

---

## 📝 文件詳解

### 1️⃣ `data_generator.py` - Phase 1: 數據層

**功能**：生成模擬的植物澆水數據

**核心函數**：

```python
get_mock_humidity() -> float
# 返回隨機的土壤濕度 (0-100%)

get_mock_weather_6h() -> dict
# 返回 6 小時天氣預報：
# {
#   "precipitation_prob": int,     # 降雨機率 (%)
#   "temperature": float,          # 溫度 (°C)
#   "humidity": int,               # 空氣濕度 (%)
#   "wind_speed": float            # 風速 (km/h)
# }
```

**快速測試**：
```bash
python data_generator.py
```

**輸出示例**：
```
土壤濕度: 42.3%
天氣預報:
  - 降雨機率: 30.0%
  - 溫度: 25.5°C
  - 空氣濕度: 65%
  - 風速: 5.2 km/h
```

---

### 2️⃣ `prompts.py` - Phase 2: LLM 提示詞

**功能**：定義澆水決策的系統提示詞和用戶提示詞

**核心函數**：

```python
get_system_prompt() -> str
# 返回系統提示詞，定義 LLM 的角色和決策規則

get_user_prompt(
    humidity: float,
    precipitation_prob: float,
    temperature: float,
    humidity_air: int,
    wind_speed: float
) -> str
# 根據參數生成用戶提示詞
```

**決策規則**（嵌入在 SYSTEM_PROMPT 中）：

| 土壤濕度 | 決策傾向 | 說明 |
|---------|--------|------|
| **< 20%** | 🔴 必須澆水 | 土壤極度乾燥 |
| **20-30%** | 🟡 傾向澆水 | 結合天氣判斷 |
| **30-70%** | 🟢 綜合判斷 | 考慮降雨、溫度、風速 |
| **70-80%** | 🟡 傾向不澆 | 土壤潮濕 |
| **> 80%** | 🔴 不澆水 | 過度潮濕 |

**優先級順序**：
1. 土壤濕度（最重要）
2. 溫度 + 降雨
3. 風速
4. 空氣濕度

**快速測試**：
```bash
python prompts.py
```

**輸出示例**：
```
=== 系統提示詞 ===
你是一個植物澆水決策助手...
[完整的系統提示內容]

=== 用戶提示詞範例 ===
當前植物狀況：
- 土壤濕度：35.2%
- 6小時降雨機率：20.0%
...
```

---

### 3️⃣ `test_prompts.py` - Phase 2: 提示詞測試

**功能**：驗證提示詞的有效性和邊界情況

**測試場景**（7 個邊界情況）：

```python
test_cases = [
    ("極度乾燥", {"humidity": 10, ...}),      # 應該澆水
    ("有雨預報", {"humidity": 50, "rain": 70, ...}),  # 應該不澆
    ("高溫無雨", {"humidity": 45, "temp": 35, ...}),  # 應該澆水
    ("過度潮濕", {"humidity": 85, ...}),      # 應該不澆
    # ... 還有 3 個
]
```

**快速測試**：
```bash
python test_prompts.py
```

**輸出示例**：
```
測試 1: 極度乾燥 (濕度 10%)
✅ 通過 - 決策: 澆水

測試 2: 有雨預報 (濕度 50%, 降雨 70%)
✅ 通過 - 決策: 不澆水

...
```

---

## 🚀 如何使用 v1

### 環境要求

```bash
# Python 3.10+
python --version

# 安裝依賴
pip install -r ../requirements.txt
```

### 配置 API Key

在根目錄編輯 `.env`：
```
GOOGLE_API_KEY=your_google_genai_api_key_here
```

### 運行現有代碼

#### 方式 1：測試數據生成
```bash
python data_generator.py
```

#### 方式 2：查看提示詞
```bash
python prompts.py
```

#### 方式 3：驗證提示詞邊界情況
```bash
python test_prompts.py
```

---

## 📊 Phase 1-2 進度

### Phase 1: 基礎環境與數據層 ✅ 100%

- ✅ 環境配置（Python, pip, venv）
- ✅ 依賴安裝（google-genai, python-dotenv）
- ✅ 模擬數據生成（data_generator.py）
- ✅ 測試驗證

**檔案**：`data_generator.py`

### Phase 2: LLM 提示詞設計 🟡 50%

**已完成**：
- ✅ SYSTEM_PROMPT 設計（含 5 級濕度評估、3 條邊界規則、4 層優先級）
- ✅ USER_PROMPT_TEMPLATE 設計
- ✅ 邊界情況測試（7 個場景）

**待完成**：
- [ ] 用 Gemini API 手工驗證輸出格式
- [ ] 調整提示詞以提高決策準確度
- [ ] 確認 JSON 輸出結構的一致性

**檔案**：`prompts.py`, `test_prompts.py`

---

## 🔄 後續步驟（Phase 3-4）

### Phase 3: 核心決策邏輯（待實現）

**目標**：實現完整的 WaterAgent 類

```python
class WaterAgent:
    def __init__(self, api_key: str):
        self.client = genai.Client(api_key=api_key)

    def decide(self, humidity: float, weather_6h: dict) -> dict:
        # 調用 Gemini LLM
        # 返回決策結果
        pass
```

**預期檔案**：`water_agent.py`

### Phase 4: 主程式與集成（待實現）

**目標**：完整的 end-to-end 流程

```python
if __name__ == "__main__":
    # 1. 初始化 Agent
    agent = WaterAgent(api_key)

    # 2. 獲取數據
    humidity = get_mock_humidity()
    weather = get_mock_weather_6h()

    # 3. 做出決策
    result = agent.decide(humidity, weather)

    # 4. 格式化輸出
    print(result)
```

**預期檔案**：`main.py`

---

## 💡 設計理念

### 為什麼是 Agent-First？

**v0（硬編碼）** 的問題：
```python
# 寫死的邏輯，無法應對邊界情況
if humidity < 30:
    return "澆水"
elif humidity > 70:
    return "不澆水"
# 其他情況呢？
```

**v1（Agent-First）** 的優勢：
```
用自然語言定義規則 → LLM 靈活推理 → 適應任何情況
```

### 關鍵特點

✅ **無硬編碼** - 決策完全由 LLM 推理
✅ **易於迭代** - 改提示詞 > 改代碼
✅ **可解釋性高** - LLM 會說明推理過程
✅ **適應性強** - 自動應對邊界情況

詳見：[../agent%20first設計理念.md](../agent%20first設計理念.md)

---

## 🧪 測試與驗證

### 手工測試（不需要 API）

```bash
# 只測試提示詞結構
python prompts.py
python test_prompts.py
```

### 集成測試（需要 API，Phase 3+）

```bash
# 使用實際 Gemini 進行測試
python water_agent.py
python main.py
```

---

## 🔧 常見問題

### Q1: 為什麼用 Phase 1-2 拆分？

**Phase 1（數據層）**：
- 與 LLM 無關，支持快速迭代
- 可以獨立測試

**Phase 2（提示詞設計）**：
- 純文本設計，不涉及 API 調用
- 可以獨立驗證格式

### Q2: 為什麼不直接用 Phase 3-4？

**原因**：
1. Phase 1-2 的代碼可以獨立驗證
2. 降低 API 調用成本
3. 建立可靠的 "規則基準"

### Q3: 提示詞什麼時候用 API 測試？

**Phase 2 完成後**（Phase 3），改進提示詞時需要用 API 驗證：
- 測試 LLM 的實際輸出
- 調整不符預期的決策
- 驗證 JSON 格式一致性

---

## 📚 相關文檔

| 文檔 | 用途 |
|------|------|
| `../readme.md` | v0 vs v1 對比、完整項目總覽 |
| `../CLAUDE.md` | 開發環境與指南 |
| `../開發計劃.md` | 完整 5-Phase 計劃 |
| `../開發進度表.md` | 進度追蹤與工作清單 |
| `../agent%20first設計理念.md` | 設計理念與架構說明 |

---

## ✨ 下一步

1. **現在**：運行本目錄的三個文件進行驗證
   ```bash
   python data_generator.py
   python prompts.py
   python test_prompts.py
   ```

2. **後續**：實現 Phase 3-4
   - 創建 `water_agent.py`
   - 創建 `main.py`
   - 與 Gemini API 集成

3. **最終**：Phase 5 優化與部署
   - 集成真實 Sensor
   - 集成天氣 API
   - 定時執行

---

**版本**：v1 (Phase 1-2)
**最後更新**：2026-07-02
**狀態**：🟡 進行中 (Phase 2 測試中)
