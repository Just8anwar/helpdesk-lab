// Moorhop: a tiny practice game for the helpdesk lab.
// It fails in the same ways as real games: anti-cheat, broken settings, no connection.
// Start it with /check to test without a window. The exit code tells you the result.
using System;
using System.Drawing;
using System.IO;
using System.Net;
using System.ServiceProcess;
using System.Threading;
using System.Windows.Forms;

static class Moorhop
{
    const string Version = "1.4.2";
    const string UpdateAddress = "http://play.corp.larkmoor.test/moorhop/version.txt";

    static readonly string SettingsFile = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData),
        "Larkmoor Games", "Moorhop", "settings.ini");
    static readonly string LogFile = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "Moorhop", "moorhop.log");

    [STAThread]
    static int Main(string[] args)
    {
        bool checkOnly = args.Length > 0 && args[0] == "/check";
        Log("---- Moorhop " + Version + " starting on " + Environment.MachineName + " ----");

        string guard = ReadGuardState();
        Log("MoorGuard anti-cheat service: " + guard);
        if (guard != "Running")
        {
            Log("ERROR MH-101: the anti-cheat is not running");
            if (!checkOnly)
            {
                MessageBox.Show(
                    "The MoorGuard anti-cheat is not running.\n\n" +
                    "Restart your PC and try again. If this keeps happening, contact Player Support.\n\n" +
                    "Error MH-101", "Moorhop", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            return 101;
        }

        int width, height;
        if (!ReadScreenSize(out width, out height))
        {
            // Like many real games: no message on the screen, only a line in the log.
            Log("FATAL: cannot create a window of " + width + " x " + height + " from " + SettingsFile);
            return 102;
        }
        Log("Screen size: " + width + " x " + height);

        if (checkOnly) { return AskUpdateServer() ? 0 : 103; }

        Application.EnableVisualStyles();
        using (var connecting = new ConnectingWindow(AskUpdateServer))
        {
            if (connecting.ShowDialog() != DialogResult.OK)
            {
                Log("Closed by the player while connecting");
                return 103;
            }
        }
        Log("Game started");
        Application.Run(new GameWindow(width, height));
        Log("Game closed normally");
        return 0;
    }

    static string ReadGuardState()
    {
        try
        {
            using (var service = new ServiceController("MoorGuard")) { return service.Status.ToString(); }
        }
        catch (Exception problem) { return "not found (" + problem.Message + ")"; }
    }

    static bool ReadScreenSize(out int width, out int height)
    {
        width = 0;
        height = 0;
        if (!File.Exists(SettingsFile))
        {
            Directory.CreateDirectory(Path.GetDirectoryName(SettingsFile));
            File.WriteAllText(SettingsFile, "Width=960\r\nHeight=540\r\nFullscreen=0\r\n");
            Log("Settings file was missing, made a new one: " + SettingsFile);
        }
        foreach (string line in File.ReadAllLines(SettingsFile))
        {
            string[] parts = line.Split('=');
            if (parts.Length != 2) { continue; }
            if (parts[0].Trim() == "Width") { int.TryParse(parts[1].Trim(), out width); }
            if (parts[0].Trim() == "Height") { int.TryParse(parts[1].Trim(), out height); }
        }
        return width >= 640 && width <= 7680 && height >= 360 && height <= 4320;
    }

    static bool AskUpdateServer()
    {
        try
        {
            var request = (HttpWebRequest)WebRequest.Create(UpdateAddress);
            request.Proxy = null;
            request.Timeout = 5000;
            using (var response = request.GetResponse())
            using (var reader = new StreamReader(response.GetResponseStream()))
            {
                Log("Update server answered: " + reader.ReadToEnd().Trim());
                return true;
            }
        }
        catch (Exception problem)
        {
            Exception cause = problem.InnerException ?? problem;
            Log("ERROR MH-303: no answer from " + UpdateAddress + ": " + cause.Message);
            return false;
        }
    }

    internal static void Log(string text)
    {
        try
        {
            Directory.CreateDirectory(Path.GetDirectoryName(LogFile));
            File.AppendAllText(LogFile, DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "  " + text + Environment.NewLine);
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }
}

// Shows "Connecting" until the update server answers.
class ConnectingWindow : Form
{
    public ConnectingWindow(Func<bool> askServer)
    {
        Text = "Moorhop";
        ClientSize = new Size(420, 140);
        StartPosition = FormStartPosition.CenterScreen;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        BackColor = Color.FromArgb(24, 44, 37);
        Controls.Add(new Label
        {
            Text = "Connecting to the Larkmoor servers...",
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 12F),
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleCenter
        });
        Shown += delegate
        {
            var worker = new Thread(delegate()
            {
                while (!IsDisposed)
                {
                    if (askServer())
                    {
                        try { Invoke((MethodInvoker)delegate { DialogResult = DialogResult.OK; }); }
                        catch (InvalidOperationException) { }
                        return;
                    }
                    Thread.Sleep(3000);
                }
            });
            worker.IsBackground = true;
            worker.Start();
        };
    }
}

// The game itself: press Space to jump over the reeds.
class GameWindow : Form
{
    readonly System.Windows.Forms.Timer clock = new System.Windows.Forms.Timer();
    float frogHeight, frogSpeed, reedX;
    int score, best;

    public GameWindow(int width, int height)
    {
        Text = "Moorhop - press Space to hop";
        ClientSize = new Size(width, height);
        StartPosition = FormStartPosition.CenterScreen;
        DoubleBuffered = true;
        BackColor = Color.FromArgb(188, 214, 190);
        reedX = width;
        KeyDown += delegate(object sender, KeyEventArgs key)
        {
            if (key.KeyCode == Keys.Space && frogHeight <= 0) { frogSpeed = 15; }
        };
        clock.Interval = 16;
        clock.Tick += delegate { MoveEverything(); Invalidate(); };
        clock.Start();
    }

    void MoveEverything()
    {
        frogHeight = Math.Max(0, frogHeight + frogSpeed);
        frogSpeed = frogHeight > 0 ? frogSpeed - 0.8F : 0;
        reedX -= 7 + score * 0.3F;
        if (reedX < -30) { reedX = ClientSize.Width; score++; best = Math.Max(best, score); }
        if (reedX < 140 && reedX > 70 && frogHeight < 60) { score = 0; reedX = ClientSize.Width; }
    }

    protected override void OnPaint(PaintEventArgs e)
    {
        base.OnPaint(e);
        int ground = ClientSize.Height - 90;
        using (var font = new Font("Segoe UI", 14F))
        {
            e.Graphics.FillRectangle(Brushes.DarkOliveGreen, 0, ground, ClientSize.Width, 90);
            float top = ground - 40 - frogHeight;
            e.Graphics.FillEllipse(Brushes.ForestGreen, 90, top, 50, 40);
            e.Graphics.FillEllipse(Brushes.White, 112, top - 8, 16, 16);
            e.Graphics.FillEllipse(Brushes.Black, 119, top - 3, 6, 6);
            e.Graphics.FillRectangle(Brushes.SaddleBrown, reedX, ground - 60, 22, 60);
            e.Graphics.DrawString("Score " + score + "   Best " + best, font, Brushes.Black, 16, 12);
        }
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) { clock.Dispose(); }
        base.Dispose(disposing);
    }
}
