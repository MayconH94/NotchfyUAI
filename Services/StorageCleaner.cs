using System.IO;
using System.Runtime.InteropServices;

namespace IlhaDinamica.Services;

public sealed class CleanReport
{
    public long BytesFreed { get; init; }
    public int FilesDeleted { get; init; }
    public long RecycleBinBytes { get; init; }
    public long DiskFreeBytes { get; init; }
    public long DiskTotalBytes { get; init; }
}

public sealed class AnalyzeReport
{
    public long TempBytes { get; init; }
    public int TempFiles { get; init; }
    public long RecycleBinBytes { get; init; }
    public long RecycleBinItems { get; init; }
    public long DiskFreeBytes { get; init; }
    public long DiskTotalBytes { get; init; }
    public long TotalCleanableBytes => TempBytes + RecycleBinBytes;
}

public static class StorageCleaner
{
    private const uint SHERB_NOCONFIRMATION = 0x00000001;
    private const uint SHERB_NOPROGRESSUI = 0x00000002;
    private const uint SHERB_NOSOUND = 0x00000004;

    [StructLayout(LayoutKind.Sequential, Pack = 4)]
    private struct SHQUERYRBINFO
    {
        public int cbSize;
        public long i64Size;
        public long i64NumItems;
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    private static extern int SHQueryRecycleBin(string? pszRootPath, ref SHQUERYRBINFO pSHQueryRBInfo);

    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    private static extern int SHEmptyRecycleBin(IntPtr hwnd, string? pszRootPath, uint dwFlags);

    private static IEnumerable<string> GetSafeTargetFolders()
    {
        var dirs = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            Path.GetTempPath(),
            @"C:\Windows\Temp",
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "CrashDumps")
        };
        return dirs.Where(Directory.Exists);
    }

    private static (long Bytes, long Items) QueryRecycleBin()
    {
        var info = new SHQUERYRBINFO { cbSize = Marshal.SizeOf<SHQUERYRBINFO>() };
        int hr = SHQueryRecycleBin(null, ref info);
        return hr == 0 ? (info.i64Size, info.i64NumItems) : (0, 0);
    }

    private static (long Free, long Total) GetSystemDriveInfo()
    {
        try
        {
            var root = Path.GetPathRoot(Environment.SystemDirectory) ?? @"C:\";
            var drive = new DriveInfo(root);
            return (drive.AvailableFreeSpace, drive.TotalSize);
        }
        catch
        {
            return (0, 0);
        }
    }

    public static Task<AnalyzeReport> AnalyzeAsync() => Task.Run(() =>
    {
        long tempBytes = 0;
        int tempFiles = 0;

        foreach (var folder in GetSafeTargetFolders())
        {
            try
            {
                foreach (var file in Directory.EnumerateFiles(folder, "*", new EnumerationOptions
                {
                    IgnoreInaccessible = true,
                    RecurseSubdirectories = true
                }))
                {
                    try
                    {
                        var fi = new FileInfo(file);
                        tempBytes += fi.Length;
                        tempFiles++;
                    }
                    catch { }
                }
            }
            catch { }
        }

        var (rbBytes, rbItems) = QueryRecycleBin();
        var (free, total) = GetSystemDriveInfo();

        return new AnalyzeReport
        {
            TempBytes = tempBytes,
            TempFiles = tempFiles,
            RecycleBinBytes = rbBytes,
            RecycleBinItems = rbItems,
            DiskFreeBytes = free,
            DiskTotalBytes = total
        };
    });

    public static Task<CleanReport> CleanAsync(bool emptyRecycleBin = true) => Task.Run(() =>
    {
        long freed = 0;
        int deleted = 0;

        foreach (var folder in GetSafeTargetFolders())
        {
            try
            {
                foreach (var file in Directory.EnumerateFiles(folder, "*", new EnumerationOptions
                {
                    IgnoreInaccessible = true,
                    RecurseSubdirectories = true
                }))
                {
                    try
                    {
                        var fi = new FileInfo(file);
                        long len = fi.Length;
                        fi.IsReadOnly = false;
                        fi.Delete();
                        freed += len;
                        deleted++;
                    }
                    catch { }
                }

                foreach (var dir in Directory.EnumerateDirectories(folder))
                {
                    try { Directory.Delete(dir, recursive: true); } catch { }
                }
            }
            catch { }
        }

        long rbFreed = 0;
        if (emptyRecycleBin)
        {
            var (rbBytes, rbItems) = QueryRecycleBin();
            if (rbBytes > 0 || rbItems > 0)
            {
                int hr = SHEmptyRecycleBin(IntPtr.Zero, null, SHERB_NOCONFIRMATION | SHERB_NOPROGRESSUI | SHERB_NOSOUND);
                if (hr == 0)
                {
                    rbFreed = rbBytes;
                    freed += rbBytes;
                }
            }
        }

        var (free, total) = GetSystemDriveInfo();

        return new CleanReport
        {
            BytesFreed = freed,
            FilesDeleted = deleted,
            RecycleBinBytes = rbFreed,
            DiskFreeBytes = free,
            DiskTotalBytes = total
        };
    });

    public static string FormatBytes(long bytes)
    {
        if (bytes < 1024) return $"{bytes} B";
        double kb = bytes / 1024.0;
        if (kb < 1024) return $"{kb:F1} KB";
        double mb = kb / 1024.0;
        if (mb < 1024) return $"{mb:F1} MB";
        double gb = mb / 1024.0;
        return $"{gb:F2} GB";
    }
}
