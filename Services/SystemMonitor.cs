using System.IO;
using System.Runtime.InteropServices;

namespace IlhaDinamica.Services;

public sealed class SystemStats
{
    public double CpuPercent { get; init; }
    public int RamPercent { get; init; }
    public int DiskPercent { get; init; }
    public double RamUsedGb { get; init; }
    public double RamTotalGb { get; init; }
    public int? BatteryPercent { get; init; }
    public bool Charging { get; init; }
}

public sealed class SystemMonitor
{
    private ulong _lastIdle;
    private ulong _lastKernel;
    private ulong _lastUser;

    public SystemMonitor()
    {
        SampleCpu();
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct FILETIME
    {
        public uint dwLowDateTime;
        public uint dwHighDateTime;
        public ulong ToUInt64() => ((ulong)dwHighDateTime << 32) | dwLowDateTime;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct MEMORYSTATUSEX
    {
        public uint dwLength;
        public uint dwMemoryLoad;
        public ulong ullTotalPhys;
        public ulong ullAvailPhys;
        public ulong ullTotalPageFile;
        public ulong ullAvailPageFile;
        public ulong ullTotalVirtual;
        public ulong ullAvailVirtual;
        public ulong ullAvailExtendedVirtual;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct SYSTEM_POWER_STATUS
    {
        public byte ACLineStatus;
        public byte BatteryFlag;
        public byte BatteryLifePercent;
        public byte SystemStatusFlag;
        public uint BatteryLifeTime;
        public uint BatteryFullLifeTime;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetSystemTimes(out FILETIME lpIdleTime, out FILETIME lpKernelTime, out FILETIME lpUserTime);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GlobalMemoryStatusEx(ref MEMORYSTATUSEX lpBuffer);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool GetSystemPowerStatus(out SYSTEM_POWER_STATUS lpSystemPowerStatus);

    private double SampleCpu()
    {
        if (!GetSystemTimes(out var idle, out var kernel, out var user))
            return 0.0;

        ulong idleT = idle.ToUInt64();
        ulong kernelT = kernel.ToUInt64();
        ulong userT = user.ToUInt64();

        ulong dIdle = idleT - _lastIdle;
        ulong dKernel = kernelT - _lastKernel;
        ulong dUser = userT - _lastUser;

        _lastIdle = idleT;
        _lastKernel = kernelT;
        _lastUser = userT;

        ulong total = dKernel + dUser;
        if (total == 0) return 0.0;

        double usage = (total - dIdle) * 100.0 / total;
        return Math.Round(Math.Clamp(usage, 0.0, 100.0), 1);
    }

    public SystemStats GetStats()
    {
        var mem = new MEMORYSTATUSEX { dwLength = (uint)Marshal.SizeOf<MEMORYSTATUSEX>() };
        GlobalMemoryStatusEx(ref mem);

        double totalGb = Math.Round(mem.ullTotalPhys / (1024.0 * 1024.0 * 1024.0), 1);
        double usedGb = Math.Round((mem.ullTotalPhys - mem.ullAvailPhys) / (1024.0 * 1024.0 * 1024.0), 1);

        GetSystemPowerStatus(out var power);
        int? battery = power.BatteryLifePercent == 255 ? null : power.BatteryLifePercent;

        int diskPct = 0;
        try
        {
            var root = Path.GetPathRoot(Environment.SystemDirectory) ?? @"C:\";
            var drive = new DriveInfo(root);
            if (drive.TotalSize > 0)
                diskPct = (int)Math.Round((drive.TotalSize - drive.AvailableFreeSpace) * 100.0 / drive.TotalSize);
        }
        catch { }

        return new SystemStats
        {
            CpuPercent = SampleCpu(),
            RamPercent = (int)mem.dwMemoryLoad,
            DiskPercent = diskPct,
            RamUsedGb = usedGb,
            RamTotalGb = totalGb,
            BatteryPercent = battery,
            Charging = power.ACLineStatus == 1
        };
    }
}
