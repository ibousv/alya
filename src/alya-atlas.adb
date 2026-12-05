package body Alya.Atlas is

   function Tile_Index (C : Character) return Natural is
     (Character'Pos (C) - Character'Pos (' '));

   function Tile_X (C : Character) return X_Range is
     ((Tile_Index (C) rem Tiles_Per_Row) * Tile_Size);

   function Tile_Y (C : Character) return Y_Range is
     ((Tile_Index (C) / Tiles_Per_Row) * Tile_Size);

   function Glyph_On (C : Character; GX : Natural; GY : Natural) return Boolean is
     (Alya.Font.Bit (Alya.Font.Rows (C) (GY + 1), GX));

   function Cover (X : X_Range; Y : Y_Range) return Byte is
      Index : constant Natural :=
        X / Tile_Size + (Y / Tile_Size) * Tiles_Per_Row;
      GX : constant Natural := X rem Tile_Size;
      GY : constant Natural := Y rem Tile_Size;
   begin
      if Index > Last_Index then
         return 0;
      end if;
      declare
         C : constant Character := Character'Val (Index + Character'Pos (' '));
      begin
         if Glyph_On (C, GX, GY) then
            return 255;
         end if;
         return 0;
      end;
   end Cover;

end Alya.Atlas;
