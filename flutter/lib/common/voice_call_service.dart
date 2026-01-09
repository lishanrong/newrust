import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/auth_manager.dart';
import 'package:flutter_hbb/models/platform_model.dart';

/// 语音通话服务 - 支持多种第三方SDK
/// 
/// 支持的provider:
/// - agora: 声网Agora
/// - tencent: 腾讯云TRTC  
/// - zego: 即构ZEGO
/// 
/// 使用方法:
/// 1. 在后台配置语音服务商和AppId/AppKey
/// 2. 调用 VoiceCallService.instance.startCall(channelId) 开始通话
/// 3. 调用 VoiceCallService.instance.endCall() 结束通话
class VoiceCallService {
  static final VoiceCallService instance = VoiceCallService._();
  VoiceCallService._();

  bool _initialized = false;
  bool _inCall = false;
  String? _currentChannel;

  String get provider => AuthManager.instance.voiceProvider.value;
  String get appId => AuthManager.instance.voiceAppId.value;
  String get appKey => AuthManager.instance.voiceAppKey.value;

  bool get isConfigured => provider.isNotEmpty && appId.isNotEmpty;
  bool get isInCall => _inCall;

  /// 初始化语音SDK
  Future<bool> initialize() async {
    if (_initialized) return true;
    if (!isConfigured) {
      debugPrint('[VoiceCallService] Not configured, skip initialization');
      return false;
    }

    debugPrint('[VoiceCallService] Initializing with provider: $provider');

    try {
      switch (provider.toLowerCase()) {
        case 'agora':
          return await _initAgora();
        case 'tencent':
          return await _initTencent();
        case 'zego':
          return await _initZego();
        default:
          debugPrint('[VoiceCallService] Unknown provider: $provider');
          return false;
      }
    } catch (e) {
      debugPrint('[VoiceCallService] Initialize error: $e');
      return false;
    }
  }

  /// 开始语音通话
  /// [channelId] 频道ID，通常使用peerId或sessionId
  /// [userId] 用户ID，可选
  Future<bool> startCall(String channelId, {String? userId}) async {
    if (_inCall) {
      debugPrint('[VoiceCallService] Already in call');
      return false;
    }

    if (!_initialized) {
      final success = await initialize();
      if (!success) return false;
    }

    debugPrint('[VoiceCallService] Starting call in channel: $channelId');

    try {
      switch (provider.toLowerCase()) {
        case 'agora':
          return await _startAgoraCall(channelId, userId: userId);
        case 'tencent':
          return await _startTencentCall(channelId, userId: userId);
        case 'zego':
          return await _startZegoCall(channelId, userId: userId);
        default:
          return false;
      }
    } catch (e) {
      debugPrint('[VoiceCallService] Start call error: $e');
      return false;
    }
  }

  /// 结束语音通话
  Future<void> endCall() async {
    if (!_inCall) return;

    debugPrint('[VoiceCallService] Ending call');

    try {
      switch (provider.toLowerCase()) {
        case 'agora':
          await _endAgoraCall();
          break;
        case 'tencent':
          await _endTencentCall();
          break;
        case 'zego':
          await _endZegoCall();
          break;
      }
    } catch (e) {
      debugPrint('[VoiceCallService] End call error: $e');
    }

    _inCall = false;
    _currentChannel = null;
  }

  /// 静音/取消静音
  Future<void> setMuted(bool muted) async {
    // 根据provider调用对应SDK的静音方法
    debugPrint('[VoiceCallService] Set muted: $muted');
  }

  /// 释放资源
  Future<void> dispose() async {
    await endCall();
    _initialized = false;
  }

  // ==================== Agora SDK ====================
  // 需要添加依赖: agora_rtc_engine: ^6.2.0
  
  Future<bool> _initAgora() async {
    debugPrint('[VoiceCallService] Initializing Agora SDK...');
    
    // TODO: 实际集成时取消注释
    // import 'package:agora_rtc_engine/agora_rtc_engine.dart';
    // 
    // _agoraEngine = createAgoraRtcEngine();
    // await _agoraEngine!.initialize(RtcEngineContext(
    //   appId: appId,
    //   channelProfile: ChannelProfileType.channelProfileCommunication,
    // ));
    // await _agoraEngine!.enableAudio();
    // await _agoraEngine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    
    _initialized = true;
    debugPrint('[VoiceCallService] Agora SDK initialized (stub)');
    return true;
  }

  Future<bool> _startAgoraCall(String channelId, {String? userId}) async {
    debugPrint('[VoiceCallService] Joining Agora channel: $channelId');
    
    // TODO: 实际集成时取消注释
    // final token = appKey; // 或者从服务器获取动态token
    // await _agoraEngine!.joinChannel(
    //   token: token,
    //   channelId: channelId,
    //   uid: int.tryParse(userId ?? '0') ?? 0,
    //   options: ChannelMediaOptions(
    //     autoSubscribeAudio: true,
    //     publishMicrophoneTrack: true,
    //   ),
    // );
    
    _inCall = true;
    _currentChannel = channelId;
    return true;
  }

  Future<void> _endAgoraCall() async {
    // TODO: 实际集成时取消注释
    // await _agoraEngine!.leaveChannel();
    debugPrint('[VoiceCallService] Left Agora channel');
  }

  // ==================== Tencent TRTC ====================
  // 需要添加依赖: tencent_trtc_cloud: ^latest
  
  Future<bool> _initTencent() async {
    debugPrint('[VoiceCallService] Initializing Tencent TRTC SDK...');
    
    // TODO: 实际集成时取消注释
    // import 'package:tencent_trtc_cloud/trtc_cloud.dart';
    // 
    // _trtcCloud = await TRTCCloud.sharedInstance();
    
    _initialized = true;
    debugPrint('[VoiceCallService] Tencent TRTC initialized (stub)');
    return true;
  }

  Future<bool> _startTencentCall(String channelId, {String? userId}) async {
    debugPrint('[VoiceCallService] Entering TRTC room: $channelId');
    
    // TODO: 实际集成时取消注释
    // final sdkAppId = int.tryParse(appId) ?? 0;
    // final userSig = appKey; // 或者从服务器获取
    // 
    // await _trtcCloud!.enterRoom(
    //   TRTCParams(
    //     sdkAppId: sdkAppId,
    //     userId: userId ?? 'user_${DateTime.now().millisecondsSinceEpoch}',
    //     userSig: userSig,
    //     roomId: int.tryParse(channelId) ?? channelId.hashCode,
    //   ),
    //   TRTCCloudDef.TRTC_APP_SCENE_AUDIOCALL,
    // );
    // await _trtcCloud!.startLocalAudio(TRTCCloudDef.TRTC_AUDIO_QUALITY_SPEECH);
    
    _inCall = true;
    _currentChannel = channelId;
    return true;
  }

  Future<void> _endTencentCall() async {
    // TODO: 实际集成时取消注释
    // await _trtcCloud!.stopLocalAudio();
    // await _trtcCloud!.exitRoom();
    debugPrint('[VoiceCallService] Exited TRTC room');
  }

  // ==================== ZEGO Express ====================
  // 需要添加依赖: zego_express_engine: ^latest
  
  Future<bool> _initZego() async {
    debugPrint('[VoiceCallService] Initializing ZEGO SDK...');
    
    // TODO: 实际集成时取消注释
    // import 'package:zego_express_engine/zego_express_engine.dart';
    // 
    // final appIdInt = int.tryParse(appId) ?? 0;
    // await ZegoExpressEngine.createEngineWithProfile(
    //   ZegoEngineProfile(
    //     appIdInt,
    //     ZegoScenario.Communication,
    //     appSign: appKey,
    //   ),
    // );
    
    _initialized = true;
    debugPrint('[VoiceCallService] ZEGO SDK initialized (stub)');
    return true;
  }

  Future<bool> _startZegoCall(String channelId, {String? userId}) async {
    debugPrint('[VoiceCallService] Logging into ZEGO room: $channelId');
    
    // TODO: 实际集成时取消注释
    // final zegoUserId = userId ?? 'user_${DateTime.now().millisecondsSinceEpoch}';
    // await ZegoExpressEngine.instance.loginRoom(
    //   channelId,
    //   ZegoUser(zegoUserId, zegoUserId),
    // );
    // await ZegoExpressEngine.instance.startPublishingStream('stream_$zegoUserId');
    
    _inCall = true;
    _currentChannel = channelId;
    return true;
  }

  Future<void> _endZegoCall() async {
    // TODO: 实际集成时取消注释
    // await ZegoExpressEngine.instance.stopPublishingStream();
    // await ZegoExpressEngine.instance.logoutRoom();
    debugPrint('[VoiceCallService] Logged out ZEGO room');
  }
}

/// 语音通话状态枚举
enum VoiceCallState {
  idle,
  connecting,
  connected,
  reconnecting,
  failed,
}

