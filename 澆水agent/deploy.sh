#!/bin/bash

# 澇水Agent 一鍵部署腳本
# 用法: bash deploy.sh <Google_API_Key>

set -e  # 任何命令失敗就停止

# 檢查參數
if [ -z "$1" ]; then
    echo "❌ 缺少 Google API Key"
    echo "用法: bash deploy.sh <your_google_api_key>"
    exit 1
fi

API_KEY="$1"
PROJECT_DIR="/home/watering-agent-system/澆水agent"

echo "🚀 開始部署澇水Agent..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 步驟 1: 更新系統
echo "📦 步驟 1: 更新系統..."
apt update && apt upgrade -y
apt install -y git curl wget python3.12 python3.12-venv python3-pip

# 步驟 2: 克隆項目
echo "📥 步驟 2: 克隆項目..."
cd /home
if [ ! -d "watering-agent-system" ]; then
    git clone https://github.com/pppeee861005/watering-agent-system.git
else
    echo "   ✅ 項目已存在，跳過克隆"
fi

# 步驟 3: 進入項目目錄
cd "$PROJECT_DIR"

# 步驟 4: 創建虛擬環境
echo "🐍 步驟 3: 創建虛擬環境..."
if [ ! -d "venv" ]; then
    python3.12 -m venv venv
else
    echo "   ✅ 虛擬環境已存在"
fi

# 步驟 5: 激活虛擬環境並安裝依賴
echo "📚 步驟 4: 安裝依賴..."
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# 步驟 6: 配置 .env
echo "🔑 步驟 5: 配置 API Key..."
cat > .env << EOF
GOOGLE_API_KEY=$API_KEY
EOF
chmod 600 .env  # 保護權限
echo "   ✅ .env 已創建"

# 步驟 7: 測試運行
echo "🧪 步驟 6: 測試運行..."
python data_generator.py
echo ""
echo "   ✅ 數據生成測試通過"

# 步驟 8: 測試 v0 版本
echo "🧪 步驟 7: 測試 v0 版本..."
python v0/main.py
echo ""
echo "   ✅ v0 版本測試通過"

# 步驟 9: 安裝 APScheduler（用於定時執行）
echo "⏰ 步驟 8: 安裝定時任務工具..."
pip install APScheduler

# 步驟 10: 創建啟動腳本
echo "📝 步驟 9: 創建啟動腳本..."
cat > start_agent.sh << 'EOF_SCRIPT'
#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
python v0/main.py
EOF_SCRIPT
chmod +x start_agent.sh
echo "   ✅ 啟動腳本已創建"

# 步驟 11: 顯示信息
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ 部署成功！"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📂 項目位置: $PROJECT_DIR"
echo "🔑 API Key: 已保存到 .env"
echo ""
echo "🚀 快速開始："
echo "   1. 進入項目目錄："
echo "      cd $PROJECT_DIR"
echo ""
echo "   2. 激活虛擬環境："
echo "      source venv/bin/activate"
echo ""
echo "   3. 運行澇水Agent："
echo "      python v0/main.py"
echo ""
echo "   或使用啟動腳本："
echo "      bash start_agent.sh"
echo ""
echo "📊 檢查虛擬環境："
echo "   python --version"
echo "   pip list | grep -E 'google-genai|python-dotenv'"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
