// Запускає Phone Clipboard Island без чорного вікна. Якщо програма вже працює, просто показує її вікно.
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("Phone Clipboard Island")]
[assembly: AssemblyProduct("Phone Clipboard Island")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Launcher
{
    [DllImport("user32.dll")] static extern bool AllowSetForegroundWindow(int id);

    [STAThread]
    static void Main(string[] args)
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        bool quiet = Array.IndexOf(args, "--quiet") >= 0;
        try
        {
            Mutex running;
            if (Mutex.TryOpenExisting(@"Local\PhoneClipboard", out running))
            {
                running.Dispose();
                if (quiet) return;
                AllowSetForegroundWindow(-1);
                EventWaitHandle show;
                if (EventWaitHandle.TryOpenExisting(@"Local\PhoneClipboard.Show", out show)) show.Set();
                else MessageBox.Show("Уже працює старіша версія програми. Закрийте її: права кнопка на іконці біля годинника, «Вийти з програми». Потім запустіть цю ще раз.\n\nAn older version is already running. Quit it from the icon near the clock, then start this one again.", "Phone Clipboard Island", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }
            string shell = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
            var start = new ProcessStartInfo(shell, "-NoProfile -ExecutionPolicy Bypass -STA -File \"" + Path.Combine(dir, "server.ps1") + "\"" + (quiet ? " -Quiet" : ""));
            start.UseShellExecute = false;
            start.CreateNoWindow = true;
            start.WorkingDirectory = dir;
            Process.Start(start);
        }
        catch (Exception e)
        {
            MessageBox.Show(e.Message, "Phone Clipboard Island", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}
