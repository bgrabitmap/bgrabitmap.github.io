program vector;

(* Examples of the "Vectorial shapes" page (docs/features/vector.html).
   See drawing.lpr for how snippets and pictures are produced. *)

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Classes, SysUtils, BGRABitmap, BGRABitmapTypes, BGRASVG, BGRASVGShapes,
  BGRASVGType, BGRAUnits, BGRAPath, BGRATransform;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet svg }
const
  BadgeSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">' +
    '  <defs>' +
    '    <linearGradient id="g" x1="0" y1="0" x2="0" y2="1">' +
    '      <stop offset="0" stop-color="#7be0a8"/>' +
    '      <stop offset="1" stop-color="#1a9e58"/>' +
    '    </linearGradient>' +
    '  </defs>' +
    '  <circle cx="50" cy="50" r="45" fill="url(#g)"' +
    '          stroke="#105030" stroke-width="3"/>' +
    '  <path d="M30 52 L45 67 L72 36" fill="none" stroke="white"' +
    '        stroke-width="9" stroke-linecap="round"' +
    '        stroke-linejoin="round"/>' +
    '</svg>';

procedure DrawSvg(bmp: TBGRABitmap);
var
  svg: TBGRASVG;
begin
  svg := TBGRASVG.CreateFromString(BadgeSvg);
  // the same picture at three sizes, always sharp
  svg.StretchDraw(bmp.Canvas2D, 20, 150, 50, 50);
  svg.StretchDraw(bmp.Canvas2D, 90, 110, 90, 90);
  svg.StretchDraw(bmp.Canvas2D, 195, 35, 165, 165);
  svg.Free;
end;
{ #end }

{ #snippet build }
procedure BuildSvg(bmp: TBGRABitmap; AFileName: string);
var
  svg: TBGRASVG;
  i: integer;
  petal: TSVGEllipse;
begin
  svg := TBGRASVG.Create(200, 200, cuPixel);
  // a flower made of rotated ellipses
  for i := 0 to 7 do
  begin
    petal := svg.Content.AppendEllipse(0, -45, 22, 45);
    petal.fillColor := BGRA(255, 120 + i * 15, 60, 200);
    petal.strokeColor := BGRA(160, 60, 20);
    petal.strokeWidth := FloatWithCSSUnit(2, cuCustom);
    petal.matrix[cuCustom] := AffineMatrixTranslation(100, 100) *
      AffineMatrixRotationDeg(i * 45);
  end;
  svg.Content.AppendCircle(100, 100, 22).fillColor := BGRA(110, 70, 30);

  svg.StretchDraw(bmp.Canvas2D, 80, 10, 200, 200);
  svg.SaveToFile(AFileName); // a standard SVG file
  svg.Free;
end;
{ #end }

{ #snippet path }
procedure DrawSvgPath(bmp: TBGRABitmap);
const
  // a heart, as in the "d" attribute of an SVG path
  HeartData = 'M 0,-15 C 0,-30 -25,-30 -25,-10 C -25,5 -10,15 0,25 ' +
              'C 10,15 25,5 25,-10 C 25,-30 0,-30 0,-15 Z';
var
  path: TBGRAPath;
  i: integer;
begin
  path := TBGRAPath.Create(HeartData);
  for i := 0 to 4 do
    bmp.DrawPath(path,
      AffineMatrixTranslation(35 + i * 68, 110) *
      AffineMatrixScale(0.7 + i * 0.2, 0.7 + i * 0.2) *
      AffineMatrixRotationDeg(i * 10 - 20),
      BGRA(120, 0, 40), 2, BGRA(255, 60 + i * 30, 120, 220));
  path.Free;
end;
{ #end }

type
  TDrawProc = procedure(bmp: TBGRABitmap);

procedure Render(AName: string; AProc: TDrawProc; AOutputDir: string);
var
  bmp: TBGRABitmap;
begin
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight, BGRAWhite);
  try
    AProc(bmp);
    bmp.SaveToFile(IncludeTrailingPathDelimiter(AOutputDir) + 'vector-' + AName + '.png');
  finally
    bmp.Free;
  end;
end;

var
  outputDir, tempFile: string;
  bmp: TBGRABitmap;
  reloaded: TBGRASVG;
  i, ellipses: integer;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('svg', @DrawSvg, outputDir);
  Render('path', @DrawSvgPath, outputDir);

  // build an SVG, save it and check that it can be read again
  tempFile := GetTempFileName('', 'vector') + '.svg';
  bmp := TBGRABitmap.Create(ImageWidth, ImageHeight, BGRAWhite);
  BuildSvg(bmp, tempFile);
  bmp.SaveToFile(IncludeTrailingPathDelimiter(outputDir) + 'vector-build.png');
  bmp.Free;
  reloaded := TBGRASVG.Create(tempFile);
  ellipses := 0;
  for i := 0 to reloaded.Content.ElementCount - 1 do
    if reloaded.Content.ElementObject[i] is TSVGEllipse then inc(ellipses);
  Assert(ellipses = 8);
  Assert(reloaded.WidthAsPixel = 200);
  reloaded.Free;
  DeleteFile(tempFile);
end.
