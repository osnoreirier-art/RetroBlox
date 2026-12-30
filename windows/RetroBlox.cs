// Unpacks the game and opens it in its own window (Microsoft Edge app mode).
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;

class RetroBlox
{
    static void Main()
    {
        var dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "RetroBlox");
        Directory.CreateDirectory(dir);
        var page = Path.Combine(dir, "index.html");
        using (var from = Assembly.GetExecutingAssembly().GetManifestResourceStream("index.html"))
        using (var to = File.Create(page))
            from.CopyTo(to);
        var url = new Uri(page).AbsoluteUri;
        try { Process.Start("msedge.exe", "--app=\"" + url + "\" --start-maximized"); }
        catch (Exception) { Process.Start(page); }
    }
}
