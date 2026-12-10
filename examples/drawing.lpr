program drawing;

(* Examples of the "Advanced drawing" page (docs/features/drawing.html).

  Each example is a procedure between "{ #snippet name }" and "{ #end }".
  build.py copies these procedures into the page and runs this program to
  render docs/features/images/drawing-<name>.png, so that the code shown
  on the website is the code that produced the pictures. *)

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  SysUtils, BGRAGraphics, BGRABitmap, BGRABitmapTypes, BGRAGradientScanner,
  BGRACanvas2D;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet shapes }
procedure DrawShapes(bmp: TBGRABitmap);
begin
  // rounded rectangle with a 3 pixel border and a semi-transparent fill
  bmp.RoundRectAntialias(20, 20, 170, 120, 20, 20,
    BGRA(32, 120, 80), 3, BGRA(32, 191, 107, 128));

  // ellipse drawn on top, the colors blend thanks to the alpha channel
  bmp.FillEllipseAntialias(200, 90, 90, 60, BGRA(255, 160, 0, 160));
  bmp.EllipseAntialias(200, 90, 90, 60, BGRA(200, 100, 0), 2);

  // thick polyline with round joins and caps
  bmp.JoinStyle := pjsRound;
  bmp.LineCap := pecRound;
  bmp.DrawPolyLineAntialias([PointF(40, 190), PointF(120, 150),
    PointF(200, 195), PointF(320, 140)], BGRA(70, 70, 200), 12);
end;
{ #end }

{ #snippet pens }
procedure DrawPens(bmp: TBGRABitmap);
var
  y: integer;
  style: TPenStyle;
begin
  // predefined dash styles
  y := 30;
  for style in [psSolid, psDash, psDot, psDashDot] do
  begin
    bmp.PenStyle := style;
    bmp.DrawLineAntialias(20, y, 160, y, BGRA(60, 60, 60), 4);
    inc(y, 30);
  end;

  // custom dash pattern, expressed in multiples of the pen width
  bmp.CustomPenStyle := BGRAPenStyle(4, 1, 1, 1);
  bmp.DrawLineAntialias(20, y, 160, y, BGRA(32, 191, 107), 4);
  bmp.PenStyle := psSolid;

  // arrows at both ends of a curve
  bmp.ArrowStartAsTriangle(0, True);
  bmp.ArrowEndAsClassic;
  bmp.ArrowEndSize := PointF(3, 3);
  bmp.LineCap := pecFlat;
  bmp.DrawPolyLineAntialias(bmp.ComputeOpenedSpline([PointF(200, 190),
    PointF(220, 60), PointF(290, 160), PointF(330, 30)], ssCrossing),
    BGRA(200, 60, 60), 5);
  bmp.ArrowStartAsNone;
  bmp.ArrowEndAsNone;
end;
{ #end }

{ #snippet gradients }
procedure DrawGradients(bmp: TBGRABitmap);
var
  colors: TBGRAMultiGradient;
  scanner: TBGRAGradientScanner;
begin
  // linear gradient between two colors
  bmp.GradientFill(10, 10, 170, 105, BGRA(32, 191, 107), BGRA(0, 80, 160),
    gtLinear, PointF(10, 10), PointF(170, 105), dmSet);

  // radial gradient, from the center to the given radius
  bmp.GradientFill(190, 10, 350, 105, BGRA(255, 230, 120), BGRA(200, 40, 60),
    gtRadial, PointF(270, 57), PointF(350, 57), dmSet);

  // gradient with several colors, used as a texture to fill a shape
  colors := TBGRAMultiGradient.Create([CSSRed, CSSGold, CSSLimeGreen,
    CSSDodgerBlue, CSSRed], [0, 0.25, 0.5, 0.75, 1], True);
  scanner := TBGRAGradientScanner.Create(colors, gtAngular,
    PointF(180, 162), PointF(260, 162));
  bmp.FillRoundRectAntialias(40, 120, 320, 205, 30, 30, scanner);
  scanner.Free;
  colors.Free;
end;
{ #end }

{ #snippet canvas2d }
procedure DrawWithCanvas2D(bmp: TBGRABitmap);
var
  ctx: TBGRACanvas2D;
  grad: IBGRACanvasGradient2D;
begin
  ctx := bmp.Canvas2D;

  // heart shape made of Bézier curves
  ctx.beginPath;
  ctx.moveTo(180, 75);
  ctx.bezierCurveTo(180, 40, 120, 30, 110, 75);
  ctx.bezierCurveTo(100, 120, 170, 160, 180, 195);
  ctx.bezierCurveTo(190, 160, 260, 120, 250, 75);
  ctx.bezierCurveTo(240, 30, 180, 40, 180, 75);

  // filled with a gradient and a soft shadow
  grad := ctx.createLinearGradient(110, 40, 250, 195);
  grad.addColorStop(0, '#ff6f91');
  grad.addColorStop(1, '#c0144c');
  ctx.fillStyle(grad);
  ctx.shadowColor('rgba(0,0,0,0.4)');
  ctx.shadowBlur := 12;
  ctx.shadowOffset := PointF(5, 5);
  ctx.fill;

  // outline without shadow
  ctx.shadowColor('transparent');
  ctx.strokeStyle('#7a0026');
  ctx.lineWidth := 3;
  ctx.stroke;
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
    bmp.SaveToFile(IncludeTrailingPathDelimiter(AOutputDir) + 'drawing-' + AName + '.png');
  finally
    bmp.Free;
  end;
end;

var
  outputDir: string;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('shapes', @DrawShapes, outputDir);
  Render('pens', @DrawPens, outputDir);
  Render('gradients', @DrawGradients, outputDir);
  Render('canvas2d', @DrawWithCanvas2D, outputDir);
end.
