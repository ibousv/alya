with Interfaces;

with Alya.Cells;

package Alya.Raster is

   pragma Preelaborate (Alya.Raster);

   type Frame (Width : Positive; Height : Positive) is tagged limited private;

   procedure Clear (F : in out Frame; With_Color : Alya.Cells.Rgb);

   procedure Draw_Screen
     (F        : in out Frame;
      S        : Alya.Cells.Screen;
      Origin_X : Natural := 0;
      Origin_Y : Natural := 0)
   with
     Pre => Origin_X < F.Width and Origin_Y < F.Height;

   function Pixel (F : Frame; X : Positive; Y : Positive) return Alya.Cells.Rgb with
     Pre => X <= F.Width and Y <= F.Height;

private

   type Pixel_Word is new Interfaces.Unsigned_32;

   type Pixel_Grid is array (Positive range <>, Positive range <>) of Pixel_Word;

   type Frame (Width : Positive; Height : Positive) is tagged limited record
      Pixels : Pixel_Grid (1 .. Height, 1 .. Width);
   end record;

end Alya.Raster;
