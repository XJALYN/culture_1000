# iOS内购配置说明

## 1. App Store Connect配置

### 步骤1: 创建App ID
在 [App Store Connect](https://appstoreconnect.apple.com) 中：
1. 创建新的App ID（Bundle ID: `com.culture.app.culture-1000`）
2. 确保启用In-App Purchase能力

### 步骤2: 创建内购项目
在App Store Connect的"功能" -> "App内购买项目"中添加产品：

#### 产品: 解锁全部领域
- **产品ID**: `unlock_all_categorie`
- **类型**: 非消耗型项目 (Non-Consumable)
- **价格**: ¥18
- **名称**: 解锁全部领域
- **描述**: 解锁所有8个知识领域，无需逐个闯关

### 步骤3: 添加沙盒测试账号
在"用户和访问" -> "沙盒技术测试员"中：
1. 创建测试账号用于开发测试
2. 使用测试账号在设备上登录进行内购测试

## 2. Xcode配置

### 启用In-App Purchase能力
1. 打开 `culture_1000/ios/Runner.xcworkspace`
2. 选择Runner target
3. 在"Signing & Capabilities"标签页
4. 点击"+ Capability"
5. 添加"In-App Purchase"

## 3. 代码中的产品ID

产品ID已在代码中定义：
```dart
// lib/models/purchase_product.dart
enum PurchaseProduct {
  unlockAll('unlock_all_categorie', '解锁全部领域', '解锁所有8个知识领域，无需逐个闯关', 18.0),
}
```

## 4. 测试流程

### 模拟器测试限制
- iOS模拟器不支持完整的内购功能
- 需要在真实iOS设备上测试

### 真机测试步骤
1. 在Xcode中运行App到真机
2. 使用沙盒测试账号登录（Settings -> App Store -> Sandbox Account）
3. 在App中点击商店购买产品
4. 系统会显示沙盒购买确认对话框
5. 点击购买即可完成测试购买

## 5. 注意事项

- 非消耗型项目可以恢复购买（已实现）
- 已购买状态存储在本地（已实现）
- 价格在App Store Connect中配置后自动显示
- 测试时使用沙盒账号，不会被实际收费