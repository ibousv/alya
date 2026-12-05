with Alya.Font;

package body Alya.Raster is

   use type Interfaces.Unsigned_8;

   use type Interfaces.Unsigned_32;

   Cell_Px : constant := 8;

   Alpha_Byte : constant Interfaces.Unsigned_32 := 16#FF#;

   function Pack (C : Alya.Cells.Rgb) return Pixel_Word is
     (Pixel_Word (Interfaces.Shift_Left (Interfaces.Unsigned_32 (C.R), 16))
      or Pixel_Word (Interfaces.Shift_Left (Interfaces.Unsigned_32 (C.G), 8))
      or Pixel_Word (C.B)
      or Pixel_Word (Interfaces.Shift_Left (Alpha_Byte, 24)));

   procedure Clear (F : in out Frame; With_Color : Alya.Cells.Rgb) is
      Word : constant Pixel_Word := Pack (With_Color);
   begin
      for Y in 1 .. F.Height loop
         for X in 1 .. F.Width loop
            F.Pixels (Y, X) := Word;
         end loop;
      end loop;
   end Clear;

   procedure Draw_Screen
     (F        : in out Frame;
      S        : Alya.Cells.Screen;
      Origin_X : Natural := 0;
      Origin_Y : Natural := 0)
   is
   begin
      for Row in 1 .. S.Rows loop
         declare
            Y0 : constant Natural := Origin_Y + (Row - 1) * Cell_Px;
         begin
            exit when Y0 >= F.Height;
            for Col in 1 .. S.Cols loop
               declare
                  X0 : constant Natural := Origin_X + (Col - 1) * Cell_Px;
               begin
                  exit when X0 >= F.Width;
                  declare
                     Src    : constant Character := S.Char_At (Col, Row);
                     Glyph  : constant Character :=
                       (if Alya.Font.Supported (Src) then Src else ' ');
                     Paint  : constant Alya.Cells.Style := S.Style_At (Col, Row);
                     Fg     : constant Pixel_Word := Pack (Paint.Fg);
                     Bg     : constant Pixel_Word := Pack (Paint.Bg);
                     Bits   : constant Alya.Font.Glyph_Rows :=
                       Alya.Font.Rows (Glyph);
                     Full_X : constant Boolean := X0 + Cell_Px <= F.Width;
                     Full_Y : constant Boolean := Y0 + Cell_Px <= F.Height;
                  begin
                     if Full_Y then
                        for Gy in 0 .. Cell_Px - 1 loop
                           declare
                              Y    : constant Positive := Y0 + Gy + 1;
                              Line : constant Interfaces.Unsigned_8 :=
                                Bits (Gy + 1);
                           begin
                              if Line = 0 then
                                 if Full_X then
                                    for Gx in 1 .. Cell_Px loop
                                       F.Pixels (Y, X0 + Gx) := Bg;
                                    end loop;
                                 else
                                    for Gx in 1 .. Cell_Px loop
                                       if X0 + Gx <= F.Width then
                                          F.Pixels (Y, X0 + Gx) := Bg;
                                       end if;
                                    end loop;
                                 end if;
                              else
                                 for Gx in 0 .. Cell_Px - 1 loop
                                    if Full_X
                                      or else X0 + Gx + 1 <= F.Width
                                    then
                                       if Alya.Font.Bit (Line, Gx) then
                                          F.Pixels (Y, X0 + Gx + 1) := Fg;
                                       else
                                          F.Pixels (Y, X0 + Gx + 1) := Bg;
                                       end if;
                                    end if;
                                 end loop;
                              end if;
                           end;
                        end loop;
                     else
                        for Gy in 0 .. Cell_Px - 1 loop
                           declare
                              Y : constant Natural := Y0 + Gy + 1;
                           begin
                              if Y <= F.Height then
                                 declare
                                    Line : constant Interfaces.Unsigned_8 :=
                                      Bits (Gy + 1);
                                 begin
                                    for Gx in 0 .. Cell_Px - 1 loop
                                       if X0 + Gx + 1 <= F.Width then
                                          if Alya.Font.Bit (Line, Gx) then
                                             F.Pixels (Y, X0 + Gx + 1) := Fg;
                                          else
                                             F.Pixels (Y, X0 + Gx + 1) := Bg;
                                          end if;
                                       end if;
                                    end loop;
                                 end;
                              end if;
                           end;
                        end loop;
                     end if;
                  end;
               end;
            end loop;
         end;
      end loop;
   end Draw_Screen;

   function Pixel (F : Frame; X : Positive; Y : Positive) return Alya.Cells.Rgb is
      W : constant Pixel_Word := F.Pixels (Y, X);
   begin
      return
        (R => Interfaces.Unsigned_8 (Interfaces.Shift_Right (Interfaces.Unsigned_32 (W), 16) and 16#FF#),
         G => Interfaces.Unsigned_8 (Interfaces.Shift_Right (Interfaces.Unsigned_32 (W), 8) and 16#FF#),
         B => Interfaces.Unsigned_8 (Interfaces.Unsigned_32 (W) and 16#FF#));
   end Pixel;

end Alya.Raster;
