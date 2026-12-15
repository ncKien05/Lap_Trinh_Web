using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

internal static class Launcher {
    [STAThread]
    private static void Main() {
        string script = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "start.ps1");
        if (!File.Exists(script)) { MessageBox.Show("Missing start.ps1", "Order Management"); return; }
        Process.Start(new ProcessStartInfo("powershell.exe", "-NoProfile -ExecutionPolicy Bypass -File \"" + script + "\"") { UseShellExecute = false, CreateNoWindow = true });
        Application.Run(new Form { Text = "Order Management running", Width = 360, Height = 100, StartPosition = FormStartPosition.CenterScreen });
    }
}
