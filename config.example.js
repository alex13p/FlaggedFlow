// Optional. Only needed when running FlaggedFlow from your own computer with the PowerShell server.
// Copy this file to config.js (same folder as index.html) and fill in your Entra app registration's IDs.
// Without a config.js, FlaggedFlow asks for the IDs on first run and keeps them on that device.
window.FLAGGEDFLOW_CONFIG = {
	clientId: 'YOUR-CLIENT-ID',     // Entra app registration → Application (client) ID
	tenantId: 'YOUR-TENANT-ID'      // Entra app registration → Directory (tenant) ID
};
