// MoorGuard: a pretend anti-cheat for the practice game. It runs as a Windows service and does nothing.
using System.ServiceProcess;

class MoorGuard : ServiceBase
{
    MoorGuard() { ServiceName = "MoorGuard"; }
    static void Main() { Run(new MoorGuard()); }
}
