import "../../config"
import "../../services"

BarButton {
    icon: ""
    iconColor: !Bluetooth.powered ? Colors.outline
        : (Bluetooth.devices.some(d => d.connected) ? Colors.primary : Colors.textSecondary)
    onActivated: UiState.toggle("bluetooth")
}
