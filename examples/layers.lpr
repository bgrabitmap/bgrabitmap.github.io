program layers;

(* Examples of the "Layers" page (docs/features/layers.html).
   See drawing.lpr for how snippets and pictures are produced. *)

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Classes, SysUtils, BGRABitmap, BGRABitmapTypes, BGRALayers, BGRATransform,
  BGRAGradientOriginal, BGRAOpenRaster;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet stack }
procedure DrawLayerStack(bmp: TBGRABitmap);
var
  image: TBGRALayeredBitmap;
  background, shapes, stamp: TBGRABitmap;
begin
  image := TBGRALayeredBitmap.Create(bmp.Width, bmp.Height);

  // bottom layer: a vertical gradient
  background := TBGRABitmap.Create(bmp.Width, bmp.Height);
  background.GradientFill(0, 0, bmp.Width, bmp.Height, BGRA(220, 240, 255),
    BGRA(120, 180, 230), gtLinear, PointF(0, 0), PointF(0, bmp.Height), dmSet);
  image.AddOwnedLayer(background);

  // second layer: shapes on a transparent background, half opaque
  shapes := TBGRABitmap.Create(bmp.Width, bmp.Height);
  shapes.FillEllipseAntialias(120, 110, 80, 80, BGRA(32, 191, 107));
  shapes.FillRoundRectAntialias(160, 50, 320, 170, 20, 20, BGRA(255, 160, 0));
  image.AddOwnedLayer(shapes, 160);

  // third layer: a smaller bitmap, placed with an offset
  stamp := TBGRABitmap.Create(80, 80);
  stamp.FillPolyAntialias([PointF(40, 0), PointF(80, 80), PointF(0, 80)],
    BGRA(192, 20, 76));
  image.AddOwnedLayer(stamp, Point(250, 120));

  // flatten all layers onto the destination bitmap
  image.Draw(bmp, 0, 0);
  image.Free;
end;
{ #end }

{ #snippet blend }
procedure DrawBlendModes(bmp: TBGRABitmap);
const
  Modes: array[0..3] of TBlendOperation =
    (boMultiply, boScreen, boOverlay, boDifference);
var
  image: TBGRALayeredBitmap;
  background, circles: TBGRABitmap;
  i: integer;
begin
  image := TBGRALayeredBitmap.Create(bmp.Width, bmp.Height);

  background := TBGRABitmap.Create(bmp.Width, bmp.Height);
  background.GradientFill(0, 0, bmp.Width, bmp.Height, BGRA(255, 220, 80),
    BGRA(40, 80, 160), gtLinear, PointF(0, 0), PointF(bmp.Width, 0), dmSet);
  image.AddOwnedLayer(background);

  // one layer per blend mode, each with the same circles
  for i := 0 to High(Modes) do
  begin
    circles := TBGRABitmap.Create(80, 200);
    circles.FillEllipseAntialias(40, 50, 35, 35, BGRA(230, 60, 60));
    circles.FillEllipseAntialias(40, 150, 35, 35, BGRA(60, 200, 120));
    image.AddOwnedLayer(circles, Point(10 + i * 88, 10), Modes[i]);
  end;

  image.Draw(bmp, 0, 0);
  image.Free;
end;
{ #end }

{ #snippet originals }
procedure DrawVectorLayers(bmp: TBGRABitmap);
var
  image: TBGRALayeredBitmap;
  gradient: TBGRALayerGradientOriginal;
  layer: integer;
begin
  image := TBGRALayeredBitmap.Create(bmp.Width, bmp.Height);

  // a gradient described by its parameters rather than its pixels
  gradient := TBGRALayerGradientOriginal.Create;
  gradient.GradientType := gtRadial;
  gradient.StartColor := BGRA(255, 255, 255);
  gradient.EndColor := BGRA(32, 191, 107);
  gradient.Origin := PointF(0, 0);
  gradient.XAxis := PointF(120, 0);
  gradient.YAxis := PointF(0, 60);

  // the layer is rendered from the original, here moved and rotated
  layer := image.AddLayerFromOwnedOriginal(gradient,
    AffineMatrixTranslation(180, 110) * AffineMatrixRotationDeg(-20));

  // the original stays editable: change it and render the layer again
  gradient.EndColor := BGRA(0, 80, 160);
  image.RenderLayerFromOriginal(layer);

  image.Draw(bmp, 0, 0);
  image.Free;
end;
{ #end }

{ #snippet files }
procedure SaveAndLoad(AFileName: string);
var
  image: TBGRALayeredBitmap;
  layer: TBGRABitmap;
begin
  // the format depends on the extension: register the ones you need,
  // here OpenRaster (.ora); also LazPaint (.lzp), Paint.NET (.pdn), PhoXo, SVG
  RegisterOpenRasterFormat;

  image := TBGRALayeredBitmap.Create(100, 100);
  layer := TBGRABitmap.Create(100, 100, BGRA(32, 191, 107));
  image.AddOwnedLayer(layer, boMultiply, 128);
  image.LayerName[0] := 'Green';

  image.SaveToFile(AFileName);
  image.Free;

  image := TBGRALayeredBitmap.Create;
  image.LoadFromFile(AFileName);
  Assert(image.NbLayers = 1);
  Assert(image.LayerName[0] = 'Green');
  Assert(image.BlendOperation[0] = boMultiply);
  image.Free;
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
    bmp.SaveToFile(IncludeTrailingPathDelimiter(AOutputDir) + 'layers-' + AName + '.png');
  finally
    bmp.Free;
  end;
end;

var
  outputDir, tempFile: string;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('stack', @DrawLayerStack, outputDir);
  Render('blend', @DrawBlendModes, outputDir);
  Render('originals', @DrawVectorLayers, outputDir);

  tempFile := GetTempFileName('', 'layers') + '.ora';
  SaveAndLoad(tempFile);
  DeleteFile(tempFile);
end.
