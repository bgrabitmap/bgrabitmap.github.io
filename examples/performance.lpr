program performance;

(* Examples of the "Performance" page (docs/features/performance.html).
   See drawing.lpr for how snippets and pictures are produced. *)

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Classes, SysUtils, BGRABitmap, BGRABitmapTypes;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet pixels }
procedure DrawPlasma(bmp: TBGRABitmap);
var
  x, y: integer;
  p: PBGRAPixel;
  v: single;
begin
  for y := 0 to bmp.Height - 1 do
  begin
    p := bmp.ScanLine[y]; // first pixel of the row
    for x := 0 to bmp.Width - 1 do
    begin
      v := sin(x / 17) + sin(y / 13) + sin((x + y) / 29); // -3..3
      p^ := BGRA(round(128 + 40 * v), round(128 + 100 * sin(v)),
        round(170 - 25 * v));
      inc(p); // next pixel
    end;
  end;
  bmp.InvalidateBitmap; // the pixels were changed directly
end;
{ #end }

{ #snippet sprites }
procedure DrawSprites(bmp: TBGRABitmap);
var
  sprite: TBGRABitmap;
  i: integer;
begin
  // the antialiased drawing is done once...
  sprite := TBGRABitmap.Create(24, 24);
  sprite.FillEllipseAntialias(11.5, 11.5, 10, 10, BGRA(0, 121, 107));
  sprite.FillEllipseAntialias(8, 8, 3.5, 3.5, BGRA(255, 255, 255, 190));

  // ...then the result is copied many times, which is much faster
  RandSeed := 1;
  for i := 1 to 300 do
    bmp.PutImage(Random(bmp.Width - 24), Random(bmp.Height - 24),
      sprite, dmDrawWithTransparency);
  sprite.Free;
end;
{ #end }

{ #snippet resample }
procedure ShowResample(bmp, icon: TBGRABitmap);
var
  big: TBGRABitmap;
begin
  // fastest: each pixel becomes a square
  big := icon.Resample(160, 160, rmSimpleStretch);
  bmp.PutImage(10, 30, big, dmDrawWithTransparency);
  big.Free;

  // smoother, but slower: pixels are interpolated
  icon.ResampleFilter := rfBestQuality;
  big := icon.Resample(160, 160, rmFineResample);
  bmp.PutImage(190, 30, big, dmDrawWithTransparency);
  big.Free;
end;
{ #end }

{ A small picture of 32x32 pixels to enlarge }
function MakeIcon: TBGRABitmap;
begin
  result := TBGRABitmap.Create(32, 32);
  result.FillEllipseAntialias(15.5, 15.5, 14, 14, BGRA(255, 190, 40));
  result.EllipseAntialias(15.5, 15.5, 14, 14, BGRA(160, 90, 0), 1.5);
  result.FillEllipseAntialias(11, 12, 2, 3, BGRA(80, 40, 0));
  result.FillEllipseAntialias(20, 12, 2, 3, BGRA(80, 40, 0));
  result.DrawPolyLineAntialias(result.ComputeArcRad(15.5, 17, 8, 7,
    Pi * 1.15, Pi * 1.85), BGRA(80, 40, 0), 1.8);
end;

type
  TDrawProc = procedure(bmp: TBGRABitmap);

procedure Save(bmp: TBGRABitmap; AName, AOutputDir: string);
begin
  bmp.SaveToFile(IncludeTrailingPathDelimiter(AOutputDir) +
    'performance-' + AName + '.png');
end;

procedure Render(AName: string; AProc: TDrawProc; AOutputDir: string);
var
  bmp: TBGRABitmap;
begin
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight, BGRAWhite);
  try
    AProc(bmp);
    Save(bmp, AName, AOutputDir);
  finally
    bmp.Free;
  end;
end;

var
  outputDir: string;
  bmp, icon: TBGRABitmap;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('pixels', @DrawPlasma, outputDir);
  Render('sprites', @DrawSprites, outputDir);

  icon := MakeIcon;
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight, BGRAWhite);
  ShowResample(bmp, icon);
  Save(bmp, 'resample', outputDir);
  bmp.Free;
  icon.Free;
end.
