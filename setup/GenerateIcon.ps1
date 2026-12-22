Add-Type -AssemblyName System.Drawing
$sizes=16,20,24,28,32,40,48,64,96,128,256
$w=[IO.BinaryWriter]::new([IO.File]::Create("$PSScriptRoot\..\crates\t3a-tip\res\brand.ico"))
$w.Write([uint16]0);$w.Write([uint16]1);$w.Write([uint16]$sizes.Count)
$offset=6+16*$sizes.Count
$data=foreach($n in $sizes){
 $b=[Drawing.Bitmap]::new($n,$n);$g=[Drawing.Graphics]::FromImage($b)
 $g.SmoothingMode='AntiAlias';$g.ScaleTransform($n/100,$n/100)
 $p=[Drawing.Drawing2D.GraphicsPath]::new()
 $p.AddArc(3,3,34,34,180,90);$p.AddArc(63,3,34,34,270,90);$p.AddArc(63,63,34,34,0,90);$p.AddArc(3,63,34,34,90,90);$p.CloseFigure()
 $g.FillPath([Drawing.Brushes]::White,$p);$g.DrawPath([Drawing.Pen]::new([Drawing.Color]::FromArgb(125,0,0,0),3),$p)
 $p.Reset();$p.AddLine(13,25,27,25);$p.AddBezier(27,25,56,25,56,75,27,75);$p.AddLine(27,75,13,75);$p.CloseFigure()
 $p.StartFigure();$p.AddLine(24,35,27,35);$p.AddBezier(27,35,41,35,41,65,27,65);$p.AddLine(27,65,24,65);$p.CloseFigure()
 $g.FillPath([Drawing.Brushes]::Black,$p)
 $pts=[Drawing.Point[]]@('52,25','63,25','63,45','76,25','89,25','72,49','90,75','76,75','63,54','63,75','52,75')
 $g.FillPolygon([Drawing.Brushes]::Black,$pts)
 $m=[IO.MemoryStream]::new();$b.Save($m,[Drawing.Imaging.ImageFormat]::Png)

 $w.Write([byte]($n%256));$w.Write([byte]($n%256));$w.Write([uint16]0);$w.Write([uint16]1);$w.Write([uint16]32);$w.Write([int]$m.Length);$w.Write([int]$offset);$offset+=$m.Length
 ,$m.ToArray()
 $g.Dispose();$b.Dispose()
}
foreach($bytes in $data){$w.Write([byte[]]$bytes)};$w.Close()

