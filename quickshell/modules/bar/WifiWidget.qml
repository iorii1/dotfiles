import "../../config"
import "../../services"

BarButton {
    readonly property string glyph: {
        if (!Network.wifiEnabled || !Network.connected) return "󰤭"
        if (Network.signalStrength >= 67) return "󰤨"
        if (Network.signalStrength >= 34) return "󰤢"
        if (Network.signalStrength > 0) return "󰤟"
        return "󰤯"
    }

    icon: glyph
    iconColor: !Network.wifiEnabled ? Colors.outline
        : (Network.connected ? Colors.primary : Colors.textSecondary)
    onActivated: {
        UiState.toggle("network")
        if (UiState.isOpen("network")) Network.scan()
    }
}
