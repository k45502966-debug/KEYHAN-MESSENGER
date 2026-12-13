import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:uuid/uuid.dart';
import '../core/config/webrtc_config.dart';
import '../models/call_model.dart';
import 'firestore_instance.dart';

/// سرویس واقعی تماس صوتی و تصویری WebRTC با Firestore Signaling و STUN/TURN
class WebRtcCallService {
  final FirebaseFirestore _db = keyhanFirestore;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Uuid _uuid = const Uuid();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  final RTCVideoRenderer localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer remoteRenderer = RTCVideoRenderer();

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _callSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _iceSub;

  bool isMuted = false;
  bool isCameraOff = false;
  bool isSpeakerOn = false;

  String? get uid => _auth.currentUser?.uid;

  Future<void> initRenderers() async {
    await localRenderer.initialize();
    await remoteRenderer.initialize();
  }

  Stream<CallModel?> watchIncomingCalls() {
    final meUid = uid;
    if (meUid == null) return const Stream.empty();
    return _db
        .collection('calls')
        .where('calleeId', isEqualTo: meUid)
        .where('status', isEqualTo: 'ringing')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((s) => s.docs.isEmpty ? null : CallModel.fromFirestore(s.docs.first));
  }

  Stream<List<CallModel>> watchCallHistory() {
    final meUid = uid;
    if (meUid == null) return const Stream.empty();
    return _db
        .collection('calls')
        .where('callerId', isEqualTo: meUid)
        .orderBy('createdAt', descending: true)
        .limit(40)
        .snapshots()
        .map((s) => s.docs.map(CallModel.fromFirestore).toList());
  }

  Future<String> startCall({
    required String calleeId,
    required String chatId,
    required bool isVideo,
    required void Function(String status) onStateChange,
  }) async {
    final meUid = uid;
    if (meUid == null) throw StateError('Not signed in');

    await initRenderers();
    final callId = 'call_${_uuid.v4().replaceAll('-', '')}';
    final callDoc = _db.collection('calls').doc(callId);

    _localStream = await navigator.mediaDevices.getUserMedia(
      isVideo ? WebRtcConfig.videoCallConstraints : WebRtcConfig.audioOnlyConstraints,
    );
    localRenderer.srcObject = _localStream;

    _peerConnection = await createPeerConnection(WebRtcConfig.iceConfiguration);

    for (final track in _localStream!.getTracks()) {
      await _peerConnection!.addTrack(track, _localStream!);
    }

    _peerConnection!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        remoteRenderer.srcObject = _remoteStream;
      }
    };

    _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate != null) {
        callDoc.collection('callerCandidates').add({
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid ?? '',
          'sdpMLineIndex': candidate.sdpMLineIndex ?? 0,
          'senderId': meUid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    };

    final offer = await _peerConnection!.createOffer(WebRtcConfig.offerSdpConstraints);
    await _peerConnection!.setLocalDescription(offer);

    final now = FieldValue.serverTimestamp();
    await callDoc.set({
      'callId': callId,
      'callerId': meUid,
      'calleeId': calleeId,
      'chatId': chatId,
      'type': isVideo ? 'video' : 'audio',
      'status': 'ringing',
      'offerSdp': offer.sdp ?? '',
      'offerType': offer.type ?? 'offer',
      'durationSec': 0,
      'createdAt': now,
      'updatedAt': now,
    });

    bool remoteSet = false;
    _callSub = callDoc.snapshots().listen((snap) async {
      if (!snap.exists) return;
      final call = CallModel.fromFirestore(snap);
      onStateChange(call.status);
      if (!remoteSet && call.answerSdp != null && call.answerSdp!.isNotEmpty) {
        remoteSet = true;
        await _peerConnection?.setRemoteDescription(
          RTCSessionDescription(call.answerSdp, call.answerType ?? 'answer'),
        );
      }
    });

    _iceSub = callDoc.collection('calleeCandidates').snapshots().listen((snap) {
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final d = change.doc.data();
          if (d != null) {
            _peerConnection?.addCandidate(
              RTCIceCandidate(
                d['candidate'] as String?,
                d['sdpMid'] as String?,
                (d['sdpMLineIndex'] as num?)?.toInt(),
              ),
            );
          }
        }
      }
    });

    return callId;
  }

  Future<void> answerCall({
    required CallModel call,
    required void Function(String status) onStateChange,
  }) async {
    final meUid = uid;
    if (meUid == null) return;

    await initRenderers();
    final callDoc = _db.collection('calls').doc(call.callId);

    _localStream = await navigator.mediaDevices.getUserMedia(
      call.isVideo ? WebRtcConfig.videoCallConstraints : WebRtcConfig.audioOnlyConstraints,
    );
    localRenderer.srcObject = _localStream;

    _peerConnection = await createPeerConnection(WebRtcConfig.iceConfiguration);

    for (final track in _localStream!.getTracks()) {
      await _peerConnection!.addTrack(track, _localStream!);
    }

    _peerConnection!.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        _remoteStream = event.streams[0];
        remoteRenderer.srcObject = _remoteStream;
      }
    };

    _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate != null) {
        callDoc.collection('calleeCandidates').add({
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid ?? '',
          'sdpMLineIndex': candidate.sdpMLineIndex ?? 0,
          'senderId': meUid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    };

    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(call.offerSdp, call.offerType ?? 'offer'),
    );

    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    await callDoc.update({
      'status': 'accepted',
      'answerSdp': answer.sdp ?? '',
      'answerType': answer.type ?? 'answer',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    _callSub = callDoc.snapshots().listen((snap) {
      if (snap.exists) {
        onStateChange(CallModel.fromFirestore(snap).status);
      }
    });

    _iceSub = callDoc.collection('callerCandidates').snapshots().listen((snap) {
      for (final change in snap.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final d = change.doc.data();
          if (d != null) {
            _peerConnection?.addCandidate(
              RTCIceCandidate(
                d['candidate'] as String?,
                d['sdpMid'] as String?,
                (d['sdpMLineIndex'] as num?)?.toInt(),
              ),
            );
          }
        }
      }
    });
  }

  Future<void> rejectCall(String callId) async {
    await _db.collection('calls').doc(callId).update({
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> endCall(String callId, {int durationSec = 0}) async {
    try {
      final doc = await _db.collection('calls').doc(callId).get();
      final status = doc.data()?['status'] as String?;
      if (status != null && !['ended', 'rejected', 'missed'].contains(status)) {
        await doc.reference.update({
          'status': 'ended',
          'durationSec': durationSec,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } finally {
      await disposeCall();
    }
  }

  void toggleMute() {
    isMuted = !isMuted;
    _localStream?.getAudioTracks().forEach((t) => t.enabled = !isMuted);
  }

  void toggleCamera() {
    isCameraOff = !isCameraOff;
    _localStream?.getVideoTracks().forEach((t) => t.enabled = !isCameraOff);
  }

  Future<void> switchCamera() async {
    final videoTracks = _localStream?.getVideoTracks() ?? [];
    if (videoTracks.isNotEmpty) {
      await Helper.switchCamera(videoTracks.first);
    }
  }

  Future<void> toggleSpeaker() async {
    isSpeakerOn = !isSpeakerOn;
    await Helper.setSpeakerphoneOn(isSpeakerOn);
  }

  Future<void> disposeCall() async {
    await _callSub?.cancel();
    await _iceSub?.cancel();
    _callSub = null;
    _iceSub = null;

    _localStream?.getTracks().forEach((t) => t.stop());
    await _localStream?.dispose();
    await _remoteStream?.dispose();
    await _peerConnection?.close();

    _localStream = null;
    _remoteStream = null;
    _peerConnection = null;

    await localRenderer.dispose();
    await remoteRenderer.dispose();
  }
}
