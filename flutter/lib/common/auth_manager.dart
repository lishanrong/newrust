import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/utils/http_service.dart' as http;
import 'dart:convert';

class AuthManager {
  static final AuthManager instance = AuthManager._();
  AuthManager._();

  final RxBool isActivated = false.obs;
  final RxString authCode = "".obs;
  final RxString expiryDate = "".obs;
  
  // 配置项
  final RxBool autoVoiceCall = false.obs;
  final RxBool skipPassword = false.obs;
  final RxString customUrl = "".obs;
  final RxString customUrlLabel = "".obs;
  final RxString brandName = "RustDesk".obs;
  final RxString voiceProvider = "".obs;
  final RxString voiceAppId = "".obs;
  final RxString voiceAppKey = "".obs;

  // 管理服务器地址配置
  // 在实际部署中，这个应该指向你的OSS或固定的配置服务器
  final String _ossUrl = "http://localhost:8080/oss_config.json";
  final String _defaultManagerUrl = "http://localhost:8080";

  Future<void> init() async {
    String code = await bind.mainGetLocalOption(key: 'custom-auth-code');
    if (code.isNotEmpty) {
      await _validateAndFetchConfig(code);
    }
  }

  Future<String> _fetchManagerUrl() async {
    try {
      final response = await http.get(Uri.parse(_ossUrl));
      if (response.statusCode == 200) {
        final config = jsonDecode(response.body);
        if (config['manager_url'] != null) {
          return config['manager_url'];
        }
      }
    } catch (e) {
      debugPrint("Failed to fetch OSS config: $e");
    }
    return _defaultManagerUrl;
  }

  Future<void> _validateAndFetchConfig(String code) async {
    try {
      final managerUrl = await _fetchManagerUrl();
      final deviceId = await bind.mainGetMyId();
      
      final response = await http.post(
        Uri.parse('$managerUrl/api/license/verify'),
        body: jsonEncode({"code": code, "device_id": deviceId})
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        authCode.value = code;
        isActivated.value = true;
        expiryDate.value = data['expiration'] ?? "";
        
        // 获取服务器配置
        await _fetchServerConfig(managerUrl);
      } else {
        debugPrint("License invalid: ${response.body}");
        // 可选：如果服务器说无效，清除本地授权
        // await unbind();
      }
    } catch (e) {
      debugPrint("Error validating license: $e");
    }
  }

  Future<void> _fetchServerConfig(String managerUrl) async {
    try {
      final response = await http.get(Uri.parse('$managerUrl/api/config'));
      if (response.statusCode == 200) {
        final config = jsonDecode(response.body);
        
        // 服务器配置
        if (config['id_server'] != null && config['id_server'].toString().isNotEmpty) {
          await bind.mainSetOption(key: 'custom-rendezvous-server', value: config['id_server']);
        }
        if (config['key'] != null && config['key'].toString().isNotEmpty) {
          await bind.mainSetOption(key: 'key', value: config['key']);
        }
        
        // 语音配置
        voiceProvider.value = config['voice_provider'] ?? "";
        voiceAppId.value = config['voice_app_id'] ?? "";
        voiceAppKey.value = config['voice_app_key'] ?? "";
        
        if (voiceProvider.value.isNotEmpty) {
          await bind.mainSetOption(key: 'voice-provider', value: voiceProvider.value);
          await bind.mainSetOption(key: 'voice-app-id', value: voiceAppId.value);
          await bind.mainSetOption(key: 'voice-app-key', value: voiceAppKey.value);
        }
        
        // 功能配置
        autoVoiceCall.value = config['auto_voice_call'] ?? false;
        skipPassword.value = config['skip_password'] ?? false;
        customUrl.value = config['custom_url'] ?? "";
        customUrlLabel.value = config['custom_url_label'] ?? "";
        brandName.value = config['brand_name'] ?? "RustDesk";
        
        // 保存功能配置到本地
        await bind.mainSetLocalOption(key: 'auto-voice-call', value: autoVoiceCall.value ? 'Y' : 'N');
        await bind.mainSetLocalOption(key: 'skip-password', value: skipPassword.value ? 'Y' : 'N');
        await bind.mainSetLocalOption(key: 'custom-url', value: customUrl.value);
        await bind.mainSetLocalOption(key: 'custom-url-label', value: customUrlLabel.value);
        await bind.mainSetLocalOption(key: 'brand-name', value: brandName.value);
      }
    } catch (e) {
      debugPrint("Error fetching server config: $e");
    }
  }

  Future<bool> bindCode(String code) async {
    if (code.isEmpty) return false;

    try {
      final managerUrl = await _fetchManagerUrl();
      final deviceId = await bind.mainGetMyId();

      final response = await http.post(
        Uri.parse('$managerUrl/api/license/bind'),
        body: jsonEncode({"code": code, "device_id": deviceId})
      );

      if (response.statusCode == 200) {
        await bind.mainSetLocalOption(key: 'custom-auth-code', value: code);
        authCode.value = code;
        isActivated.value = true;
        
        // 验证并获取配置
        await _validateAndFetchConfig(code);
        
        return true;
      } else {
        final err = jsonDecode(response.body);
        debugPrint("Bind failed: ${err['detail'] ?? response.body}");
        return false;
      }
    } catch (e) {
      debugPrint("Error binding code: $e");
      return false;
    }
  }

  Future<void> unbind() async {
    final code = authCode.value;
    if (code.isNotEmpty) {
      try {
        final managerUrl = await _fetchManagerUrl();
        final deviceId = await bind.mainGetMyId();
        await http.post(
          Uri.parse('$managerUrl/api/license/unbind'),
          body: jsonEncode({"code": code, "device_id": deviceId})
        );
      } catch (e) {
        debugPrint("Error unbinding: $e");
      }
    }

    await bind.mainSetLocalOption(key: 'custom-auth-code', value: '');
    authCode.value = "";
    isActivated.value = false;
    expiryDate.value = "";
  }

  bool canConnect() {
    return isActivated.value;
  }
  
  /// 检查是否应该跳过密码
  bool shouldSkipPassword() {
    return skipPassword.value;
  }
  
  /// 检查是否应该自动开启语音通话
  bool shouldAutoVoiceCall() {
    return autoVoiceCall.value && voiceProvider.value.isNotEmpty;
  }
  
  /// 获取自定义URL按钮信息
  Map<String, String>? getCustomUrlButton() {
    if (customUrl.value.isNotEmpty && customUrlLabel.value.isNotEmpty) {
      return {
        'url': customUrl.value,
        'label': customUrlLabel.value,
      };
    }
    return null;
  }
  
  /// 刷新配置
  Future<void> refreshConfig() async {
    if (authCode.value.isNotEmpty) {
      await _validateAndFetchConfig(authCode.value);
    }
  }
}

/// 授权码输入对话框
Future<bool> showAuthCodeDialog(BuildContext context) async {
  final controller = TextEditingController();
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(translate('Authorization')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            translate('Please enter authorization code'),
            style: TextStyle(color: Colors.grey[600]),
          ),
          SizedBox(height: 16),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: translate('Authorization Code'),
              hintText: 'XXXX-XXXX-XXXX-XXXX',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.key),
            ),
            textCapitalization: TextCapitalization.characters,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(translate('Cancel')),
        ),
        ElevatedButton(
          onPressed: () async {
            final code = controller.text.trim();
            if (code.isEmpty) {
              showToast(translate('Please enter authorization code'));
              return;
            }
            
            // 显示加载中
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => Center(child: CircularProgressIndicator()),
            );
            
            final success = await AuthManager.instance.bindCode(code);
            
            // 关闭加载对话框
            Navigator.of(context).pop();
            
            if (success) {
              showToast(translate('Authorization successful'));
              Navigator.of(context).pop(true);
            } else {
              showToast(translate('Authorization failed'));
            }
          },
          child: Text(translate('Confirm')),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 授权状态卡片组件
class AuthStatusCard extends StatelessWidget {
  final VoidCallback? onTap;
  
  const AuthStatusCard({Key? key, this.onTap}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isActivated = AuthManager.instance.isActivated.value;
      final code = AuthManager.instance.authCode.value;
      final expiry = AuthManager.instance.expiryDate.value;
      
      return Card(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isActivated ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isActivated ? Icons.verified : Icons.key,
                    color: isActivated ? Colors.green : Colors.orange,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isActivated ? translate('Activated') : translate('Not Activated'),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isActivated ? Colors.green : Colors.orange,
                        ),
                      ),
                      SizedBox(height: 4),
                      if (isActivated && code.isNotEmpty)
                        Text(
                          '${translate('Code')}: ${_maskCode(code)}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      if (isActivated && expiry.isNotEmpty)
                        Text(
                          '${translate('Expires')}: ${_formatExpiry(expiry)}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      if (!isActivated)
                        Text(
                          translate('Tap to activate'),
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      );
    });
  }
  
  String _maskCode(String code) {
    if (code.length <= 8) return code;
    return '${code.substring(0, 4)}****${code.substring(code.length - 4)}';
  }
  
  String _formatExpiry(String expiry) {
    try {
      final date = DateTime.parse(expiry);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return expiry;
    }
  }
}
