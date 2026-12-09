/// Interruptores: funciones que la configuración remota puede apagar. `remote_messages` apaga todos
/// los avisos. Lee la configuración guardada, así que funciona sin internet.
enum RemoteFlags {
    static func isDisabled(_ flag: String) -> Bool {
        AppConfigService.shared.config?.isFeatureDisabled(flag) ?? false
    }
}
