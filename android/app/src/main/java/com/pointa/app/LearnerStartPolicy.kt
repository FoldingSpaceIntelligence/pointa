package com.pointa.app

data class LearnerPrerequisiteState(
    val overlayGranted: Boolean,
    val runtimePermissionsRequested: Boolean,
    val missingRuntimePermissions: Boolean,
)

enum class LearnerStartStep {
    RequestOverlayPermission,
    RequestRuntimePermissions,
    RequestScreenCapture,
}

object LearnerStartPolicy {
    fun next(state: LearnerPrerequisiteState): LearnerStartStep = when {
        !state.overlayGranted -> LearnerStartStep.RequestOverlayPermission
        !state.runtimePermissionsRequested && state.missingRuntimePermissions ->
            LearnerStartStep.RequestRuntimePermissions
        else -> LearnerStartStep.RequestScreenCapture
    }
}
