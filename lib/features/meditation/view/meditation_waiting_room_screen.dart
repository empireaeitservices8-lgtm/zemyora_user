import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zemyora/features/meditation/model/meditation_models.dart';
import 'package:zemyora/features/meditation/repo/meditation_repo.dart';
import 'package:zemyora/features/meditation/view/live_meditation_session_screen.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/widgets/zemyora_animated_waiting_room.dart';

/// UI screen for Meditation Waiting Room Screen in the Meditation feature.
/// Uses APIs: POST /api/v1/yoga/bookings/{id}/waiting-room/, GET /api/v1/yoga/bookings/{id}/waiting-room/.
class MeditationWaitingRoomScreen extends StatefulWidget {
  static const String routeName = '/meditation-waiting-room';

  final MeditationBookingItem booking;

  const MeditationWaitingRoomScreen({
    super.key,
    required this.booking,
  });

  @override
  State<MeditationWaitingRoomScreen> createState() =>
      _MeditationWaitingRoomScreenState();
}

class _MeditationWaitingRoomScreenState
    extends State<MeditationWaitingRoomScreen> {
  final MeditationRepo _repo = MeditationRepo();

  YogaWaitingRoomModel? _room;
  bool _isInitialLoading = true;
  Timer? _pollTimer;

  String get _bookingApiId => widget.booking.apiId.isNotEmpty
      ? widget.booking.apiId
      : widget.booking.bookingId;

  @override
  void initState() {
    super.initState();
    _joinAndPoll(initial: true);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  /// Calls POST /api/v1/yoga/bookings/{id}/waiting-room/ once with action: JOIN,
  /// then polls GET /api/v1/yoga/bookings/{id}/waiting-room/ every 5s until coach joins.
  Future<void> _joinAndPoll({bool initial = false}) async {
    if (int.tryParse(_bookingApiId) == null) {
      if (mounted) setState(() => _isInitialLoading = false);
      return;
    }

    if (initial) setState(() => _isInitialLoading = true);
    try {
      final res = initial
          ? await _repo.waitingRoomAction(
              bookingId: _bookingApiId,
              action: 'JOIN',
            )
          : await _repo.getWaitingRoomStatus(_bookingApiId);
      if (!mounted) return;
      setState(() => _room = res);

      if (res.canStart && res.agora != null && res.agora!.roomId.isNotEmpty) {
        _pollTimer?.cancel();
      } else if (_pollTimer == null) {
        _pollTimer = Timer.periodic(
          const Duration(seconds: 5),
          (_) => _joinAndPoll(),
        );
      }
    } catch (_) {
      // Keep waiting state if a poll fails transiently.
    } finally {
      if (initial && mounted) setState(() => _isInitialLoading = false);
    }
  }

  Future<void> _leaveWaitingRoom() async {
    _pollTimer?.cancel();
    if (int.tryParse(_bookingApiId) != null) {
      setState(() => _isInitialLoading = true);
      try {
        final res = await _repo.waitingRoomAction(
          bookingId: _bookingApiId,
          action: 'LEAVE',
        );
        if (mounted) setState(() => _room = res);
      } catch (_) {
        // Still allow leaving the screen if network fails.
      } finally {
        if (mounted) setState(() => _isInitialLoading = false);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  void _enterLiveSession() {
    _pollTimer?.cancel();
    if (!mounted) return;
    final b = widget.booking;
    final withAgora = MeditationBookingItem(
      apiId: b.apiId,
      bookingId: b.bookingId,
      session: b.session,
      sessionType: b.sessionType,
      participant: b.participant,
      patientProfileId: b.patientProfileId,
      status: b.status,
      amountPaidInr: b.amountPaidInr,
      formattedAmountPaid: b.formattedAmountPaid,
      paymentStatusLabel: b.paymentStatusLabel,
      agoraSession: _room?.agora ?? b.agoraSession,
    );
    Navigator.of(context).pushReplacementNamed(
      LiveMeditationSessionScreen.routeName,
      arguments: withAgora,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZemyoraAnimatedWaitingRoom(
      sessionTitle: widget.booking.session.title,
      instructorFallback: widget.booking.session.instructor,
      patientFallback: widget.booking.participant,
      timeLabel: widget.booking.session.timeLabel,
      isInitialLoading: _isInitialLoading,
      room: _room,
      requireAgoraPayload: true,
      onEnterLiveSession: _enterLiveSession,
      onLeaveWaitingRoom: _leaveWaitingRoom,
    );
  }
}
