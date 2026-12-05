param(
    [string]$OutDir = "e:\ART_and_Avatars\PDA_Classic_Batch"
)

$cs = @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public class PdaAvatarProcessor {
    static byte Clamp(double v) {
        if (v < 0) return 0;
        if (v > 255) return 255;
        return (byte)Math.Round(v);
    }

    // Authentic S.T.A.L.K.E.R.: Clear Sky PDA portrait treatment:
    // - Tight dossier crop (normalized 0..1 rect)
    // - Desaturated, matte Zone olive-grey grading (removes AI gloss)
    // - Subtle PDA LCD scanlines + fine monochrome grain + dark vignette
    // - Clean 2px matte gunmetal PDA border
    public static void ProcessOne(string srcPath, string outPath, float rx, float ry, float rw, float rh, int outSize) {
        using (var src = new Bitmap(srcPath))
        using (var bmp = new Bitmap(outSize, outSize, PixelFormat.Format24bppRgb)) {
            int cx = (int)Math.Round(rx * src.Width);
            int cy = (int)Math.Round(ry * src.Height);
            int cw = (int)Math.Round(rw * src.Width);
            int ch = (int)Math.Round(rh * src.Height);

            using (var g = Graphics.FromImage(bmp)) {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.DrawImage(src, new Rectangle(0, 0, outSize, outSize), new Rectangle(cx, cy, cw, ch), GraphicsUnit.Pixel);
            }

            var data = bmp.LockBits(new Rectangle(0, 0, outSize, outSize), ImageLockMode.ReadWrite, PixelFormat.Format24bppRgb);
            int stride = data.Stride;
            byte[] buf = new byte[stride * outSize];
            Marshal.Copy(data.Scan0, buf, 0, buf.Length);

            var rng = new Random(srcPath.GetHashCode());
            double half = outSize * 0.5;

            for (int y = 0; y < outSize; y++) {
                // Subtle PDA LCD scanline every 3px
                double scan = (y % 3 == 0) ? 0.90 : 1.0;
                double dy = (y - half) / half;

                for (int x = 0; x < outSize; x++) {
                    double dx = (x - half) / half;
                    double dist = Math.Sqrt(dx * dx + dy * dy);
                    // Deep gritty PDA edge vignette
                    double vig = 1.0 - Math.Max(0.0, (dist - 0.52) * 0.62);
                    if (vig < 0.38) vig = 0.38;

                    int idx = y * stride + x * 3;
                    double b = buf[idx];
                    double g = buf[idx + 1];
                    double r = buf[idx + 2];

                    // Desaturate to 58% for grounded raw Clear Sky PDA look
                    double lum = 0.299 * r + 0.587 * g + 0.114 * b;
                    double sat = 0.58;
                    r = lum + (r - lum) * sat;
                    g = lum + (g - lum) * sat;
                    b = lum + (b - lum) * sat;

                    // Subtle matte S.T.A.L.K.E.R. olive-steel color cast & highlight roll-off
                    r = (r * 0.94 + 5.0);
                    g = (g * 0.97 + 6.0);
                    b = (b * 0.91 + 4.0);

                    // Slight gritty contrast curve around midtones
                    r = (r - 118.0) * 1.08 + 114.0;
                    g = (g - 118.0) * 1.08 + 114.0;
                    b = (b - 118.0) * 1.08 + 114.0;

                    // Fine monochrome sensor grain
                    double grain = (rng.NextDouble() - 0.5) * 14.0;

                    double factor = scan * vig;
                    buf[idx]     = Clamp(b * factor + grain);
                    buf[idx + 1] = Clamp(g * factor + grain);
                    buf[idx + 2] = Clamp(r * factor + grain);
                }
            }

            Marshal.Copy(buf, 0, data.Scan0, buf.Length);
            bmp.UnlockBits(data);

            // Thin authentic matte PDA inner bevel (no neon, no gloss)
            using (var g = Graphics.FromImage(bmp)) {
                using (var pDark = new Pen(Color.FromArgb(255, 18, 22, 24), 4))
                    g.DrawRectangle(pDark, 2, 2, outSize - 4, outSize - 4);
                using (var pSteel = new Pen(Color.FromArgb(190, 89, 102, 106), 1.5f))
                    g.DrawRectangle(pSteel, 4, 4, outSize - 8, outSize - 8);
            }

            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    public static void MakeContactSheet(string[] files, string[] labels, string outPath) {
        int cols = 3;
        int rows = (int)Math.Ceiling(files.Length / (double)cols);
        int cellW = 300, cellH = 340;
        int pad = 20;
        int W = cols * cellW + pad * 2;
        int H = rows * cellH + pad * 2 + 48;

        using (var sheet = new Bitmap(W, H, PixelFormat.Format24bppRgb))
        using (var g = Graphics.FromImage(sheet)) {
            g.Clear(Color.FromArgb(20, 24, 26)); // #14181a tentacle.pink PDA bg
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;

            using (var titleFont = new Font("Consolas", 14, FontStyle.Bold))
            using (var labelFont = new Font("Consolas", 10, FontStyle.Regular))
            using (var amberBrush = new SolidBrush(Color.FromArgb(232, 160, 58)))
            using (var textBrush = new SolidBrush(Color.FromArgb(238, 241, 234)))
            using (var mutedBrush = new SolidBrush(Color.FromArgb(154, 166, 160)))
            using (var cardBrush = new SolidBrush(Color.FromArgb(27, 33, 36)))
            using (var borderPen = new Pen(Color.FromArgb(89, 102, 106), 1)) {
                g.DrawString("PDA CLASSIC AVATAR BATCH  //  256x256 + 64x64 PREVIEW", titleFont, amberBrush, pad, 16);

                for (int i = 0; i < files.Length; i++) {
                    int col = i % cols;
                    int row = i / cols;
                    int x = pad + col * cellW;
                    int y = 56 + row * cellH;

                    g.FillRectangle(cardBrush, x + 6, y + 6, cellW - 12, cellH - 12);
                    g.DrawRectangle(borderPen, x + 6, y + 6, cellW - 12, cellH - 12);

                    using (var im = new Bitmap(files[i])) {
                        // Large preview (200x200)
                        g.DrawImage(im, new Rectangle(x + 18, y + 18, 200, 200));
                        // Actual 64x64 tentacle.pink PDA size preview next to it
                        g.DrawImage(im, new Rectangle(x + 226, y + 18, 60, 60));
                        g.DrawString("64px", labelFont, mutedBrush, x + 234, y + 82);
                    }
                    g.DrawString(labels[i], labelFont, textBrush, x + 18, y + 232);
                }
            }
            sheet.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# Tight mugshot/dossier crops (head & shoulders, classic S.T.A.L.K.E.R. PDA style)
$jobs = @(
    @{ Src = 'e:\ART_and_Avatars\Krosh_MISERY\01_avatar_remaster_watchtower.jpg'; Out = 'pda_krosh_bulat.png';        Rx = 0.24; Ry = 0.17; Rw = 0.56; Rh = 0.56; Label = 'Krosh[MISERY] (Bulat)' },
    @{ Src = 'e:\ART_and_Avatars\Krosh_MISERY\03_avatar_silhouette_dusk.jpg';     Out = 'pda_krosh_silhouette.png';   Rx = 0.24; Ry = 0.17; Rw = 0.50; Rh = 0.50; Label = 'Krosh[MISERY] (Dusk)' },
    @{ Src = 'e:\ART_and_Avatars\Patron\02_avatar_portrait_closeup.jpg';          Out = 'pda_patron_exo.png';         Rx = 0.14; Ry = 0.04; Rw = 0.72; Rh = 0.72; Label = 'Patron (Orange Exo)' },
    @{ Src = 'e:\ART_and_Avatars\Ginecolog\02_avatar_portrait_closeup.jpg';       Out = 'pda_ginecolog_cs.png';       Rx = 0.12; Ry = 0.03; Rw = 0.76; Rh = 0.76; Label = 'Ginecolog (Clear Sky)' },
    @{ Src = 'e:\ART_and_Avatars\Ginecolog\01_avatar_campfire_remaster.jpg';      Out = 'pda_ginecolog_campfire.png'; Rx = 0.10; Ry = 0.28; Rw = 0.42; Rh = 0.42; Label = 'Ginecolog (Campfire)' },
    @{ Src = 'e:\ART_and_Avatars\Tentacle\tentacle_svd_temp_avatar.png';          Out = 'pda_tentacle_svd.png';       Rx = 0.12; Ry = 0.05; Rw = 0.76; Rh = 0.76; Label = 'Tentacle (SVD)' }
)

$outFiles = @()
$labels = @()
foreach ($j in $jobs) {
    $dest = Join-Path $OutDir $j.Out
    [PdaAvatarProcessor]::ProcessOne($j.Src, $dest, [float]$j.Rx, [float]$j.Ry, [float]$j.Rw, [float]$j.Rh, 256)
    $outFiles += $dest
    $labels += $j.Label
    Write-Output "Created: $dest"
}

$sheetPath = Join-Path $OutDir 'pda_batch_preview.png'
[PdaAvatarProcessor]::MakeContactSheet($outFiles, $labels, $sheetPath)
Write-Output "Contact sheet: $sheetPath"
