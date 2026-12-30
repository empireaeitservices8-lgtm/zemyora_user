import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/audio_call/view_model/audio_waiting_view_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/widgets/zemyora_animated_waiting_room.dart';

/// UI screen for Audio Waiting Screen in the Audio Call feature.
/// Uses the uniform ZemyoraAnimatedWaitingRoom animation across all waiting screens.
class AudioWaitingScreen extends StatefulWidget {
  static const String routeName = '/AudioWaitingScreen';

  final AudioWaitingParams params;

  const AudioWaitingScreen({
    super.key,
    required this.params,
  });

  @override
  State<AudioWaitingScreen> createState() => _AudioWaitingScreenState();
}

class _AudioWaitingScreenState extends State<AudioWaitingScreen> {
  late final AudioWaitingViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AudioWaitingViewModel(params: widget.params);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<AudioWaitingViewModel>(
        builder: (context, vm, _) {
          final item = vm.params.appointment;
          return ZemyoraAnimatedWaitingRoom(
            title: 'Audio consultation',
            sessionTitle: '${item.doctor.specialisation} · ${item.consultationType}',
            instructorFallback: item.doctor.name,
            hostRoleLabel: 'Doctor',
            hostAvatarFallback: item.doctor.imageUrl,
            patientFallback: item.patientName,
            timeLabel: item.dateTimeLabel,
            isInitialLoading: false,
            isVideo: false,
            waitingIcon: Icons.call_outlined,
            readyIcon: Icons.call_rounded,
            primaryButtonLabel: 'Continue',
            room: YogaWaitingRoomModel(
              title: item.consultationType,
              coachJoined: false,
              coachName: item.doctor.name,
              coachAvatarUrl: item.doctor.imageUrl,
              patientJoined: true,
              patientName: item.patientName,
              canStart: false,
            ),
            onEnterLiveSession: () => vm.onContinueToCall(context),
            onLeaveWaitingRoom: () => vm.onLeaveWaitingRoom(context),
          );
        },
      ),
    );
  }
}
