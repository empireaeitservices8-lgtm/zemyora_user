import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zemyora/features/video_call/view_model/waiting_for_doctor_view_model.dart';
import 'package:zemyora/features/yoga/model/yoga_video_stream_model.dart';
import 'package:zemyora/widgets/zemyora_animated_waiting_room.dart';

/// UI screen for Waiting For Doctor Screen in the Video Call feature.
/// Uses the uniform ZemyoraAnimatedWaitingRoom animation across all waiting screens.
class WaitingForDoctorScreen extends StatefulWidget {
  static const routeName = '/WaitingForDoctorScreen';

  final WaitingForDoctorParams params;

  const WaitingForDoctorScreen({
    super.key,
    required this.params,
  });

  @override
  State<WaitingForDoctorScreen> createState() => _WaitingForDoctorScreenState();
}

class _WaitingForDoctorScreenState extends State<WaitingForDoctorScreen> {
  late final WaitingForDoctorViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = WaitingForDoctorViewModel(params: widget.params);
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
      child: Consumer<WaitingForDoctorViewModel>(
        builder: (context, vm, _) {
          final item = vm.params.appointment;
          return ZemyoraAnimatedWaitingRoom(
            title: 'Video consultation',
            sessionTitle: '${item.doctor.specialisation} · ${item.consultationType}',
            instructorFallback: item.doctor.name,
            hostRoleLabel: 'Doctor',
            hostAvatarFallback: item.doctor.imageUrl,
            patientFallback: item.patientName,
            timeLabel: vm.deviceStatusLabel,
            isInitialLoading: false,
            isVideo: true,
            waitingIcon: Icons.videocam_outlined,
            readyIcon: Icons.videocam_rounded,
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
