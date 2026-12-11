import "../../config"
import "../../services"

BarButton {
    id: btn
    icon: ""
    iconColor: btn.hovered ? Colors.error : Colors.textPrimary
    onActivated: UiState.toggle("powerMenu")
}
