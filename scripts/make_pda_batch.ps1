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

    // Aligned with references/README.md (PR #1 & Issue #2):
    // - 4:3 horizontal PDA card/profile aspect ratio (640x480)
    // - Calm, grounded Clear Sky field color tone (desaturated, no HDR/neon)
    // - NO baked-in frames, corners, logos, or heavy scanlines (PDA UI frames it)
    public static void ProcessOne(string srcPath, string outPath, float rx, float ry, float rw, float rh, int outW, int outH) {
        using (var src = new Bitmap(srcPath))
        using (var bmp = new Bitmap(outW, outH, PixelFormat.Format24bppRgb)) {
            int cx = Math.Max(0, (int)Math.Round(rx * src.Width));
            int cy = Math.Max(0, (int)Math.Round(ry * src.Height));
            int cw = Math.Min(src.Width - cx, (int)Math.Round(rw * src.Width));
            int ch = Math.Min(src.Height - cy, (int)Math.Round(rh * src.Height));

            using (var g = Graphics.FromImage(bmp)) {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.DrawImage(src, new Rectangle(0, 0, outW, outH), new Rectangle(cx, cy, cw, ch), GraphicsUnit.Pixel);
            }

            var data = bmp.LockBits(new Rectangle(0, 0, outW, outH), ImageLockMode.ReadWrite, PixelFormat.Format24bppRgb);
            int stride = data.Stride;
            byte[] buf = new byte[stride * outH];
            Marshal.Copy(data.Scan0, buf, 0, buf.Length);

            for (int y = 0; y < outH; y++) {
                for (int x = 0; x < outW; x++) {
                    int idx = y * stride + x * 3;
                    double b = buf[idx];
                    double g = buf[idx + 1];
                    double r = buf[idx + 2];

                    // Calm, natural Clear Sky field grading (soften oversaturation & harsh HDR)
                    double lum = 0.299 * r + 0.587 * g + 0.114 * b;
                    double sat = 0.72;
                    r = lum + (r - lum) * sat;
                    g = lum + (g - lum) * sat;
                    b = lum + (b - lum) * sat;

                    // Gentle matte lift on deep blacks and slight roll-off on highlights
                    r = r * 0.94 + 8.0;
                    g = g * 0.95 + 8.0;
                    b = b * 0.92 + 6.0;

                    buf[idx]     = Clamp(b);
                    buf[idx + 1] = Clamp(g);
                    buf[idx + 2] = Clamp(r);
                }
            }

            Marshal.Copy(buf, 0, data.Scan0, buf.Length);
            bmp.UnlockBits(data);
            bmp.Save(outPath, ImageFormat.Png);
        }
    }

    public static void MakeContactSheet(string[] files, string[] labels, string outPath) {
        int cols = 3;
        int rows = (int)Math.Ceiling(files.Length / (double)cols);
        int cellW = 340, cellH = 290;
        int pad = 20;
        int W = cols * cellW + pad * 2;
        int H = rows * cellH + pad * 2 + 48;

        using (var sheet = new Bitmap(W, H, PixelFormat.Format24bppRgb))
        using (var g = Graphics.FromImage(sheet)) {
            g.Clear(Color.FromArgb(20, 24, 26));
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;

            using (var titleFont = new Font("Consolas", 13, FontStyle.Bold))
            using (var labelFont = new Font("Consolas", 10, FontStyle.Regular))
            using (var amberBrush = new SolidBrush(Color.FromArgb(232, 160, 58)))
            using (var textBrush = new SolidBrush(Color.FromArgb(238, 241, 234)))
            using (var cardBrush = new SolidBrush(Color.FromArgb(27, 33, 36)))
            using (var borderPen = new Pen(Color.FromArgb(65, 76, 80), 1)) {
                g.DrawString("PDA BATCH (4:3 BORDERLESS // ANTI-PATHOS SPEC)", titleFont, amberBrush, pad, 16);

                for (int i = 0; i < files.Length; i++) {
                    int col = i % cols;
                    int row = i / cols;
                    int x = pad + col * cellW;
                    int y = 56 + row * cellH;

                    g.FillRectangle(cardBrush, x + 6, y + 6, cellW - 12, cellH - 12);
                    g.DrawRectangle(borderPen, x + 6, y + 6, cellW - 12, cellH - 12);

                    using (var im = new Bitmap(files[i])) {
                        // 4:3 PDA slot preview (296x222)
                        g.DrawImage(im, new Rectangle(x + 22, y + 18, 296, 222));
                    }
                    g.DrawString(labels[i], labelFont, textBrush, x + 22, y + 250);
                }
            }
            sheet.Save(outPath, ImageFormat.Png);
        }
    }
}
'@

Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# 4:3 borderless crops (rw : rh = 4 : 3) with safe headroom above helmet/hood
# Patron now uses Patron/03_avatar_concept_art.jpg (authentic Clear Sky exo helmet with 2 top vents, no fake neck hoses)
$jobs = @(
    @{ Src = 'e:\ART_and_Avatars\Krosh_MISERY\01_avatar_remaster_watchtower.jpg'; Out = 'pda_krosh_bulat.png';        Rx = 0.14; Ry = 0.15; Rw = 0.72; Rh = 0.54; Label = 'Krosh[MISERY] (Bulat)' },
    @{ Src = 'e:\ART_and_Avatars\Patron\03_avatar_concept_art.jpg';               Out = 'pda_patron_exo.png';         Rx = 0.24; Ry = 0.24; Rw = 0.56; Rh = 0.42; Label = 'Patron (Authentic Exo)' },
    @{ Src = 'e:\ART_and_Avatars\Ginecolog\01_avatar_campfire_remaster.jpg';      Out = 'pda_ginecolog_cs.png';       Rx = 0.05; Ry = 0.26; Rw = 0.56; Rh = 0.42; Label = 'Ginecolog (Clear Sky)' },
    @{ Src = 'e:\ART_and_Avatars\Ginecolog\02_avatar_portrait_closeup.jpg';       Out = 'pda_ginecolog_closeup.png';  Rx = 0.04; Ry = 0.02; Rw = 0.92; Rh = 0.69; Label = 'Ginecolog (Closeup)' },
    @{ Src = 'e:\ART_and_Avatars\Tentacle\tentacle_svd_temp_avatar.png';          Out = 'pda_tentacle_svd.png';       Rx = 0.04; Ry = 0.04; Rw = 0.92; Rh = 0.69; Label = 'Tentacle (SVD)' },
    @{ Src = 'e:\ART_and_Avatars\Krosh_MISERY\03_avatar_silhouette_dusk.jpg';     Out = 'pda_krosh_silhouette.png';   Rx = 0.14; Ry = 0.16; Rw = 0.72; Rh = 0.54; Label = 'Krosh[MISERY] (Dusk)' }
)

$outFiles = @()
$labels = @()
foreach ($j in $jobs) {
    $dest = Join-Path $OutDir $j.Out
    [PdaAvatarProcessor]::ProcessOne($j.Src, $dest, [float]$j.Rx, [float]$j.Ry, [float]$j.Rw, [float]$j.Rh, 640, 480)
    $outFiles += $dest
    $labels += $j.Label
    Write-Output "Created 4:3: $dest"
}

$sheetPath = Join-Path $OutDir 'pda_batch_preview.png'
[PdaAvatarProcessor]::MakeContactSheet($outFiles, $labels, $sheetPath)
Write-Output "Contact sheet: $sheetPath"
