with Interfaces;

with Alya.Font;

package Alya.Atlas is

   pragma Pure (Alya.Atlas);

   subtype Byte is Interfaces.Unsigned_8;

   Tile_Size : constant := 8;

   Tiles_Per_Row : constant := 16;

   Tile_Rows : constant := 6;

   Last_Index : constant := 94;

   Atlas_Width : constant := Tile_Size * Tiles_Per_Row;

   Atlas_Height : constant := Tile_Size * Tile_Rows;

   subtype X_Range is Natural range 0 .. Atlas_Width - 1;

   subtype Y_Range is Natural range 0 .. Atlas_Height - 1;

   function Tile_Index (C : Character) return Natural with
     Pre  => Alya.Font.Supported (C),
     Post => Tile_Index'Result < Tiles_Per_Row * Tile_Rows;

   function Tile_X (C : Character) return X_Range with
     Pre => Alya.Font.Supported (C);

   function Tile_Y (C : Character) return Y_Range with
     Pre => Alya.Font.Supported (C);

   function Glyph_On (C : Character; GX : Natural; GY : Natural) return Boolean with
     Pre  => Alya.Font.Supported (C) and GX < Tile_Size and GY < Tile_Size,
     Post => Glyph_On'Result = Alya.Font.Bit
               (Alya.Font.Rows (C) (GY + 1), GX);

   function Cover (X : X_Range; Y : Y_Range) return Byte with
     Post => Cover'Result in 0 | 255;

end Alya.Atlas;
