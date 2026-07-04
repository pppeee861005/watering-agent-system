# 🌾 澆水Agent 在 Vultr 上的完整部署指南

## 📋 前置準備

### VPS 信息
```
位置: Tokyo
IP: 108.61.160.19
用戶名: root
vCPU: 2
RAM: 8GB
Storage: 10GB
OS: Ubuntu 22.04 x64
```

### 你需要準備
- ✅ VPS 的 root 密碼（或 SSH Key）
- ✅ Google Gemini API Key（從 Google AI Studio 獲取）
- ✅ 一個 SSH 客戶端（Windows 用 PuTTY 或 WSL，Mac/Linux 用終端）

---

## 🚀 第 1 步：連接到 VPS

### **Mac / Linux / WSL 用戶**
```bash
ssh root@108.61.160.19
# 輸入密碼（在 Vultr 後台生成的初始密碼）
```

### **Windows 用戶（使用 PuTTY）**
1. 打開 PuTTY
2. Host Name: `108.61.160.19`
3. Port: `22`
4. 用戶名: `root`
5. 密碼: 輸入你的 VPS 密碼

---

## 🚀 第 2 步：更新系統

連接後，執行以下命令：

```bash
# 更新包管理器
apt update && apt upgrade -y

# 安裝必要工具
apt install -y git curl wget python3.12 python3.12-venv python3-pip
```

✅ **預期結果**：系統更新完成，看到 `done` 或類似訊息

---

## 🚀 第 3 步：克隆澇水Agent 項目

```bash
# 進入家目錄
cd /home

# 克隆項目
git clone https://github.com/pppeee861005/watering-agent-system.git

# 進入澇水agent目錄
cd watering-agent-system/澆水agent

# 檢查目錄內容
ls -la
```

✅ **預期結果**：能看到 `data_generator.py`, `requirements.txt`, `v0/`, `v1/` 等文件

---

## 🚀 第 4 步：創建 Python 虛擬環境

```bash
# 創建虛擬環境（venv）
python3.12 -m venv venv

# 激活虛擬環境
source venv/bin/activate

# 檢查 Python 版本
python --version
# 應該顯示 Python 3.12.x
```

✅ **預期結果**：命令行前面出現 `(venv)` 標記

---

## 🚀 第 5 步：安裝依賴

```bash
# 升級 pip
pip install --upgrade pip

# 安裝項目依賴
pip install -r requirements.txt

# 檢查安裝結果
pip list | grep -E "google-genai|python-dotenv"
```

✅ **預期結果**：能看到
```
google-genai      2.10.0
python-dotenv     1.2.2
```

---

## 🚀 第 6 步：配置 API Key

### 獲取 Google API Key
1. 打開 https://aistudio.google.com/apikey
2. 點擊「Create API Key」
3. 複製生成的 Key

### 在 VPS 上配置
```bash
# 創建 .env 檔案
nano .env
```

在編輯器中添加：
```
GOOGLE_API_KEY=your_api_key_here
```

**保存方法**：
- 按 `Ctrl + X`
- 按 `Y` 確認
- 按 `Enter` 保存

✅ **驗證**：
```bash
cat .env
# 應該看到你的 API Key
```

---

## 🚀 第 7 步：測試運行

### 測試 1：數據生成模塊
```bash
python data_generator.py
```

✅ **預期結果**：看到隨機生成的濕度和天氣數據
```
模擬土壤濕度: 45.2%
6小時天氣預報: {'precipitation_prob': 30, 'temperature': 25.5, ...}
```

### 測試 2：執行舊版本（v0）
```bash
python v0/main.py
```

✅ **預期結果**：看到完整的澆水決策輸出
```
決策結果：澆水
信心度：85%
...
```

---

## 🚀 第 8 步：設置定時執行（可選但推薦）

讓澇水agent 每天早上 6 點自動執行：

### 安裝 APScheduler
```bash
# 先激活虛擬環境
source venv/bin/activate

# 安裝 APScheduler
pip install APScheduler

# 檢查安裝
pip show APScheduler
```

### 創建定時執行腳本

```bash
# 創建新文件
nano scheduler.py
```

貼入以下代碼：
```python
from apscheduler.schedulers.background import BackgroundScheduler
from datetime import datetime
import os
from dotenv import load_dotenv

load_dotenv()

def run_watering_check():
    """定時執行澆水檢查"""
    print(f"[{datetime.now()}] 執行澆水檢查...")
    # 這裡可以調用你的澇水決策邏輯
    os.system("python data_generator.py")
    print(f"[{datetime.now()}] 檢查完成！")

if __name__ == "__main__":
    scheduler = BackgroundScheduler()
    # 每天早上 6 點執行
    scheduler.add_job(run_watering_check, 'cron', hour=6, minute=0)
    scheduler.start()
    
    print("定時器已啟動，每天 06:00 執行...")
    try:
        while True:
            pass
    except KeyboardInterrupt:
        scheduler.shutdown()
```

保存方法同上（Ctrl+X，Y，Enter）

### 使用 systemd 實現開機自啟（進階）

```bash
# 創建 systemd 服務文件
sudo nano /etc/systemd/system/watering-agent.service
```

添加以下內容：
```ini
[Unit]
Description=Watering Agent Service
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/home/watering-agent-system/澆水agent
Environment="PATH=/home/watering-agent-system/澆水agent/venv/bin"
ExecStart=/home/watering-agent-system/澆水agent/venv/bin/python scheduler.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

啟用服務：
```bash
# 重載 systemd
sudo systemctl daemon-reload

# 啟用服務
sudo systemctl enable watering-agent.service

# 啟動服務
sudo systemctl start watering-agent.service

# 檢查狀態
sudo systemctl status watering-agent.service
```

---

## 🚀 第 9 步：驗證部署成功

```bash
# 確保在項目目錄並激活虛擬環境
cd /home/watering-agent-system/澆水agent
source venv/bin/activate

# 運行完整測試
python -c "
from data_generator import get_mock_humidity, get_mock_weather_6h
humidity = get_mock_humidity()
weather = get_mock_weather_6h()
print(f'✅ 數據生成正常')
print(f'   土壤濕度: {humidity}%')
print(f'   天氣數據: {weather}')
"
```

✅ **成功標記**：沒有報錯，正常輸出數據

---

## ⚠️ 常見問題排查

### 問題 1: Permission Denied
```bash
# 解決方法
sudo chmod +x /home/watering-agent-system/澇水agent/*.py
```

### 問題 2: Python 模塊找不到
```bash
# 檢查虛擬環境是否激活（應該有 (venv) 標記）
source venv/bin/activate

# 重新安裝依賴
pip install -r requirements.txt
```

### 問題 3: API Key 無效
```bash
# 檢查 .env 文件
cat .env

# 驗證 API Key
python -c "from dotenv import load_dotenv; import os; load_dotenv(); print(os.getenv('GOOGLE_API_KEY'))"
```

### 問題 4: 連接超時
```bash
# 檢查防火牆
sudo ufw status

# 允許通過
sudo ufw allow 22/tcp
```

---

## 📊 部署檢查清單

- [ ] SSH 成功連接到 VPS
- [ ] 系統已更新（apt update）
- [ ] Git 已安裝
- [ ] Python 3.12+ 已安裝
- [ ] 項目已克隆
- [ ] 虛擬環境已創建並激活
- [ ] 依賴已安裝
- [ ] .env 文件已配置 API Key
- [ ] 數據生成測試通過
- [ ] v0/main.py 測試通過
- [ ] （可選）定時任務已配置

---

## 🎉 部署完成！

現在你的澇水Agent 已經在 Vultr VPS 上運行了！

### 後續可以做的事：
1. ✅ 編寫 Phase 3 代碼（water_agent.py）
2. ✅ 連接真實的土壤濕度傳感器
3. ✅ 集成天氣 API
4. ✅ 設置監控告警
5. ✅ 部署到更多 VPS 實例

---

## 📞 需要幫助？

如果遇到問題，運行以下診斷命令：
```bash
# 系統信息
uname -a

# Python 版本
python3 --version

# 虛擬環境位置
which python

# 已安裝的包
pip list

# 磁盤空間
df -h

# 內存使用
free -h
```

複製這些輸出，我可以幫你排查問題！
