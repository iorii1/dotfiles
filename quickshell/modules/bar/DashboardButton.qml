import "../../config"
import "../../services"

BarButton {
    readonly property bool alarming: Resources.cpuUsage >= 0.9
        || Resources.memoryUsage >= 0.9
        || Resources.diskUsage >= 0.9
        || (Resources.temperature > 0 && Resources.temperature >= 85)

    icon: ""
    iconColor: alarming ? Colors.error : Colors.textPrimary
    onActivated: UiState.toggle("dashboard")
}
