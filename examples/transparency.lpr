program transparency;

(* Examples of the "Transparency" page (docs/features/transparency.html).
   See drawing.lpr for how snippets and pictures are produced.
   The pictures show transparent areas as a checkerboard. *)

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Classes, SysUtils, BGRABitmap, BGRABitmapTypes, BGRAGrayscaleMask,
  BGRAGradientScanner;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet blend }
procedure DrawBlend(bmp: TBGRABitmap);
var
  sprite: TBGRABitmap;
  i: integer;
begin
  // colors with an alpha of 150: they mix where they overlap
  bmp.FillEllipseAntialias(85, 80, 55, 55, BGRA(255, 60, 60, 150));
  bmp.FillEllipseAntialias(145, 80, 55, 55, BGRA(40, 190, 70, 150));
  bmp.FillEllipseAntialias(115, 135, 55, 55, BGRA(50, 100, 255, 150));

  // an image drawn with a global opacity of 255, 160 and 70
  sprite := TBGRABitmap.Create(60, 60);
  sprite.FillRoundRectAntialias(2, 2, 57, 57, 14, 14, BGRA(0, 121, 107));
  sprite.FillEllipseAntialias(29.5, 29.5, 14, 14, BGRAWhite);
  for i := 0 to 2 do
    bmp.PutImage(270, 8 + i * 72, sprite, dmDrawWithTransparency,
      255 - i * 90);
  sprite.Free;
end;
{ #end }

{ #snippet fade }
procedure DrawFade(bmp: TBGRABitmap);
var
  mask: TGrayscaleMask;
  gradient: TBGRAGradientScanner;
  brush: TUniversalBrush;
  i: integer;
begin
  // an opaque picture
  bmp.GradientFill(0, 0, bmp.Width, bmp.Height,
    BGRA(255, 150, 30), BGRA(120, 20, 160), gtLinear,
    PointF(0, 0), PointF(bmp.Width, bmp.Height), dmSet);
  for i := 0 to 6 do
    bmp.FillEllipseAntialias(30 + i * 50, 110 + 40 * sin(i), 22, 22,
      BGRA(255, 255, 255, 120));

  // the mask, one byte per pixel: white is kept, black becomes transparent
  mask := TGrayscaleMask.Create(bmp.Width, bmp.Height);
  gradient := TBGRAGradientScanner.Create(BGRAWhite, BGRABlack, gtRadial,
    PointF(180, 110), PointF(360, 110));
  mask.ScannerBrush(brush, gradient, dmSet);
  mask.Fill(brush);
  gradient.Free;
  bmp.ApplyMask(mask);
  mask.Free;
end;
{ #end }

{ #snippet png }
procedure MakeBadge(AFileName: string);
var
  badge: TBGRABitmap;
begin
  badge := TBGRABitmap.Create(160, 160); // fully transparent at first
  badge.FillEllipseAntialias(79.5, 79.5, 75, 75, BGRA(0, 121, 107));
  badge.EraseEllipseAntialias(79.5, 79.5, 32, 32, 255); // a hole
  badge.EraseRect(0, 70, 160, 90, 128); // a half-transparent band
  badge.SaveToFile(AFileName); // PNG files keep the alpha channel
  badge.Free;
end;
{ #end }

type
  TDrawProc = procedure(bmp: TBGRABitmap);

{ Draws a picture with transparency over a checkerboard and saves it }
procedure SaveOverCheckers(APicture: TBGRABitmap; AFileName: string);
var
  view: TBGRABitmap;
begin
  view := TBGRABitmap.Create(APicture.Width, APicture.Height);
  view.DrawCheckers(Rect(0, 0, view.Width, view.Height),
    BGRAWhite, BGRA(214, 214, 214), 10, 10);
  view.PutImage(0, 0, APicture, dmDrawWithTransparency);
  view.SaveToFile(AFileName);
  view.Free;
end;

procedure Render(AName: string; AProc: TDrawProc; AOutputDir: string);
var
  bmp: TBGRABitmap;
begin
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight); // transparent
  try
    AProc(bmp);
    SaveOverCheckers(bmp, IncludeTrailingPathDelimiter(AOutputDir) +
      'transparency-' + AName + '.png');
  finally
    bmp.Free;
  end;
end;

var
  outputDir, tempFile: string;
  badge, bmp: TBGRABitmap;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('blend', @DrawBlend, outputDir);
  Render('fade', @DrawFade, outputDir);

  // save the badge, check its transparency and show it on two backgrounds
  tempFile := GetTempFileName('', 'badge') + '.png';
  MakeBadge(tempFile);
  badge := TBGRABitmap.Create(tempFile);
  DeleteFile(tempFile);
  Assert(badge.GetPixel(79, 79).alpha = 0);      // hole
  Assert(badge.GetPixel(79, 20).alpha = 255);    // ring
  Assert(badge.GetPixel(2, 2).alpha = 0);        // outside
  Assert(abs(badge.GetPixel(20, 79).alpha - 127) <= 2); // band
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight);
  bmp.PutImage(10, 30, badge, dmDrawWithTransparency);
  bmp.GradientFill(190, 30, 350, 190, BGRA(255, 210, 90), BGRA(230, 80, 60),
    gtLinear, PointF(190, 30), PointF(350, 190), dmSet);
  bmp.PutImage(190, 30, badge, dmDrawWithTransparency);
  SaveOverCheckers(bmp, IncludeTrailingPathDelimiter(outputDir) +
    'transparency-png.png');
  bmp.Free;
  badge.Free;
end.
