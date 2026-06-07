# 🤝 貢獻指南

感謝你有興趣為計劃12_watering做貢獻！

## 📋 貢獻方式

### 1️⃣ 報告 Issue

發現 bug 或有建議？
```bash
gh issue create --title "🐛 Bug: ..." --body "詳細說明"
```

**Issue 類型**：
- 🐛 Bug — 報告問題
- 💡 Enhancement — 功能建議
- 📚 Documentation — 文檔改進
- ❓ Question — 提問

### 2️⃣ Fork & Pull Request

```bash
# Fork 此倉庫
gh repo fork watering-agent-system --clone

# 創建特性分支
git checkout -b feature/你的功能

# 修改並提交
git add .
git commit -m "feat: 描述改進"

# 推送並創建 PR
git push origin feature/你的功能
gh pr create --title "feat: 你的改進"
```

### 3️⃣ 貢獻類型

| 類型 | 說明 |
|------|------|
| 代碼 | Bug 修復、新功能、性能優化 |
| 文檔 | 翻譯、改進說明、添加範例 |
| 設計 | UI/UX 改進、視覺優化 |
| 測試 | 測試用例、測試報告 |
| 社群 | 推廣、反饋、案例分享 |

---

## 📝 行為準則

- ✅ 尊重所有參與者
- ✅ 包容不同觀點
- ✅ 建設性反饋
- ✅ 禁止騷擾與歧視

---

## 🎯 開發指南

### 代碼風格
- 使用 4 個空格縮進
- 遵循 PEP 8（Python）或 Prettier（JavaScript）
- 添加有意義的註釋

### 提交信息
```
feat: 添加新功能
fix: 修復 bug
docs: 文檔改進
style: 代碼格式
refactor: 重構
test: 添加測試
```

### 測試要求
- [ ] 本地測試通過
- [ ] 覆蓋率 > 80%
- [ ] 無新的 warning

---

感謝你的貢獻！🙏
