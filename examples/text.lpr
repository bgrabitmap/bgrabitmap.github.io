program text;

(* Text examples of the feature pages.

   Vectorized text needs the outlines of the system fonts, so this program
   uses the LCL. The pictures on the website were rendered on Windows,
   other systems may choose a different font for 'Arial'.

   See drawing.lpr for how snippets and pictures are produced. *)

{ #requires LCL }

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Interfaces, Classes, SysUtils, BGRAGraphics, BGRABitmap, BGRABitmapTypes,
  BGRACanvas2D, BGRAVectorize, BGRATypewriter;

const
  ImageWidth = 360;
  ImageHeight = 220;

{ #snippet vectorized }
procedure DrawVectorizedText(bmp: TBGRABitmap);
var
  renderer: TBGRAVectorizedFontRenderer;
  font: TBGRAVectorizedFont;
  ctx: TBGRACanvas2D;
  grad: IBGRACanvasGradient2D;
begin
  // TextOut with a vectorized font: outline and shadow
  renderer := TBGRAVectorizedFontRenderer.Create;
  renderer.OutlineVisible := True;
  renderer.OutlineColor := BGRA(16, 80, 48);
  renderer.OutlineWidth := 2;
  renderer.ShadowVisible := True;
  renderer.ShadowColor := BGRA(0, 0, 0, 110);
  renderer.ShadowOffset := Point(4, 4);
  renderer.ShadowRadius := 4;
  bmp.FontRenderer := renderer; // now owned by the bitmap
  bmp.FontName := 'Arial';
  bmp.FontHeight := 48;
  bmp.FontStyle := [fsBold];
  bmp.TextOut(180, 15, 'BGRABitmap', BGRA(32, 191, 107), taCenter);

  // glyph outlines as a path: transformed and filled with a gradient
  font := TBGRAVectorizedFont.Create;
  font.Name := 'Arial';
  font.EmHeight := 50;
  font.Style := [fsBold, fsItalic];
  ctx := bmp.Canvas2D;
  ctx.save;
  ctx.translate(180, 150);
  ctx.rotate(-0.15);
  ctx.beginPath;
  font.CopyTextPathTo(ctx, 'Vector text', 0, 0, twaMiddle);
  grad := ctx.createLinearGradient(-150, 0, 150, 0);
  grad.addColorStop(0, '#ff6f91');
  grad.addColorStop(1, '#0050a0');
  ctx.fillStyle(grad);
  ctx.fill;
  ctx.restore;
  font.Free;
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
    bmp.SaveToFile(IncludeTrailingPathDelimiter(AOutputDir) + 'text-' + AName + '.png');
  finally
    bmp.Free;
  end;
end;

var
  outputDir: string;
begin
  if ParamCount >= 1 then outputDir := ParamStr(1) else outputDir := '.';
  ForceDirectories(outputDir);
  Render('vectorized', @DrawVectorizedText, outputDir);
end.
