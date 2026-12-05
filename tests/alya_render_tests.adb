with Ada.Calendar;
with Ada.Text_IO;
with Ada.Unchecked_Deallocation;
with Alya;
with Alya.Atlas;
with Alya.Checks;
with Alya.Cells;
with Alya.Font;
with Alya.Frames;
with Alya.Randoms;
with Alya.Raster;

procedure Alya_Render_Tests is

   use Alya;
   use Alya.Cells;
   use type Ada.Calendar.Time;

   type Frame_Access is access Raster.Frame;

   type Screen_Access is access Cells.Screen;

   procedure Free_Frame is new Ada.Unchecked_Deallocation
     (Raster.Frame, Frame_Access);

   procedure Free_Screen is new Ada.Unchecked_Deallocation
     (Cells.Screen, Screen_Access);

   Ink : constant Rgb := (232, 235, 240);
   Paper : constant Rgb := (24, 28, 34);
   Theme : constant Style := (Fg => Ink, Bg => Paper);

   function Lit_Count (C : Character) return Natural is
      N : Natural := 0;
      R : constant Alya.Font.Glyph_Rows := Alya.Font.Rows (C);
   begin
      for Y in 1 .. 8 loop
         for X in 0 .. 7 loop
            if Alya.Font.Bit (R (Y), X) then
               N := N + 1;
            end if;
         end loop;
      end loop;
      return N;
   end Lit_Count;

   procedure Font_Coverage is
   begin
      Checks.Section ("font coverage");
      for C in Character loop
         Checks.That
           (Alya.Font.Supported (C)
              = (C in ' ' .. '~'),
            "supported matches ascii"
              & Natural'Image (Character'Pos (C)));
      end loop;
      Checks.Equal (Lit_Count (' '), 0, "space is blank");
      Checks.That (Lit_Count ('A') >= 6, "capital A has ink");
      Checks.That (Lit_Count ('M') >= 6, "capital M has ink");
      Checks.That (Lit_Count ('W') >= 6, "capital W has ink");
      Checks.That (Lit_Count ('l') >= 4, "lowercase l has ink");
      Checks.That (Lit_Count ('0') >= 4, "digit zero has ink");
      Checks.That (Lit_Count ('!') >= 1, "bang has ink");
      Checks.That (Lit_Count ('~') >= 2, "tilde has ink");
      Checks.Equal (Natural (Alya.Font.Rows (' ') (1)), 0, "space row one");
      Checks.Equal (Natural (Alya.Font.Rows (' ') (8)), 0, "space row eight");
   end Font_Coverage;

   procedure Atlas_Mapping is
      Used : array (0 .. Alya.Atlas.Tile_Rows - 1,
                     0 .. Alya.Atlas.Tiles_Per_Row - 1) of Boolean :=
        [others => [others => False]];
   begin
      Checks.Section ("atlas mapping");
      for C in Character range ' ' .. '~' loop
         declare
            TX : constant Natural := Alya.Atlas.Tile_X (C) / 8;
            TY : constant Natural := Alya.Atlas.Tile_Y (C) / 8;
         begin
            Checks.That (not Used (TY, TX), "tile unique for"
              & Natural'Image (Character'Pos (C)));
            Used (TY, TX) := True;
         end;
      end loop;
      for C in Character range ' ' .. '~' loop
         for GY in 0 .. 7 loop
            for GX in 0 .. 7 loop
               Checks.Equal
                 (Boolean'Pos (Alya.Atlas.Glyph_On (C, GX, GY)),
                  Boolean'Pos
                    (Alya.Font.Bit (Alya.Font.Rows (C) (GY + 1), GX)),
                  "glyph on matches font bit");
            end loop;
         end loop;
      end loop;
      for Y in Alya.Atlas.Y_Range loop
         for X in Alya.Atlas.X_Range loop
            declare
               Index : constant Natural :=
                 X / 8 + (Y / 8) * 16;
               On : constant Boolean :=
                 Index <= Alya.Atlas.Last_Index
                   and then Alya.Font.Bit
                     (Alya.Font.Rows
                        (Character'Val (Index + Character'Pos (' ')))
                        (Y rem 8 + 1),
                      X rem 8);
            begin
               Checks.That
                 (Natural (Alya.Atlas.Cover (X, Y))
                    = (if On then 255 else 0),
                  "cover matches glyph");
            end;
         end loop;
      end loop;
   end Atlas_Mapping;

   procedure Cells_Scripted is
      S : Cells.Screen (24, 8);
   begin
      Checks.Section ("cells scripted");
      Checks.Equal (S.Cols, 24, "screen cols");
      Checks.Equal (S.Rows, 8, "screen rows");
      Checks.That (S.Default_Style = White_On_Black, "default style");
      S.Put ('A', 1, 1, Theme);
      Checks.Equal (S.Char_At (1, 1), 'A', "char put");
      Checks.That (S.Style_At (1, 1) = Theme, "style put");
      Checks.Equal (S.Char_At (2, 1), ' ', "neighbor untouched");
      S.Put_String ("Hello", 2, 2, Theme);
      Checks.Equal (S.Char_At (2, 2), 'H', "string first");
      Checks.Equal (S.Char_At (6, 2), 'o', "string last");
      Checks.Equal (S.Char_At (7, 2), ' ', "string stops");
      S.Put_String ("0123456789ABCDEF", 20, 3, Theme);
      Checks.Equal (S.Char_At (24, 3), '4', "clip at edge");
      Checks.Equal (S.Char_At (19, 3), ' ', "before string empty");
      S.Fill_Row (4, '=', Theme);
      Checks.Equal (S.Char_At (24, 4), '=', "fill row last");
      Checks.Equal (S.Char_At (1, 4), '=', "fill row first");
      S.Put ('1', 1, 1, Theme);
      S.Put ('2', 1, 2, Theme);
      S.Put ('3', 1, 3, Theme);
      S.Put ('4', 1, 4, Theme);
      S.Scroll_Up (2);
      Checks.Equal (S.Char_At (1, 1), '3', "scroll moves row up");
      Checks.Equal (S.Char_At (1, 2), '4', "scroll second row");
      Checks.Equal (S.Char_At (1, 7), ' ', "scroll clears bottom");
      Checks.Equal (S.Char_At (1, 8), ' ', "scroll clears last");
      S.Set_Default (Black_On_White);
      S.Clear;
      Checks.Equal (S.Char_At (1, 1), ' ', "clear blank");
      Checks.That (S.Style_At (1, 1) = Black_On_White, "clear uses default");
   end Cells_Scripted;

   procedure Cells_Property is
      MC : constant := 20;
      MR : constant := 9;
      Ops : constant := 4_000;
      G : Alya.Randoms.Generator;
      S : Cells.Screen (MC, MR);
      Model_Char : array (1 .. MR, 1 .. MC) of Character :=
        [others => [others => ' ']];
      Model_Style : array (1 .. MR, 1 .. MC) of Style :=
        [others => [others => White_On_Black]];
      Base : Style := White_On_Black;

      procedure Sync (Step : Natural) is
      begin
         for R in 1 .. MR loop
            for C in 1 .. MC loop
               Checks.Equal (S.Char_At (C, R), Model_Char (R, C),
                 "model char sync" & Natural'Image (Step));
               Checks.That (S.Style_At (C, R) = Model_Style (R, C),
                 "model style sync" & Natural'Image (Step));
            end loop;
         end loop;
      end Sync;

      procedure Model_Scroll (Count : Positive) is
      begin
         for R in 1 .. MR - Count loop
            for C in 1 .. MC loop
               Model_Char (R, C) := Model_Char (R + Count, C);
               Model_Style (R, C) := Model_Style (R + Count, C);
            end loop;
         end loop;
         for R in MR - Count + 1 .. MR loop
            for C in 1 .. MC loop
               Model_Char (R, C) := ' ';
               Model_Style (R, C) := Base;
            end loop;
         end loop;
      end Model_Scroll;

   begin
      Checks.Section ("cells property");
      Alya.Randoms.Reset (G, Seed => 202_611_02);
      for Step in 1 .. Ops loop
         case Alya.Randoms.Draw (G, 0, 7) is
            when 0 .. 1 =>
               declare
                  Col : constant Natural := Alya.Randoms.Draw (G, 1, MC);
                  Row : constant Natural := Alya.Randoms.Draw (G, 1, MR);
                  Ch  : constant Character :=
                    Character'Val (Alya.Randoms.Draw (G, 0, 255));
               begin
                  S.Put (Ch, Col, Row, Theme);
                  Model_Char (Row, Col) := Ch;
                  Model_Style (Row, Col) := Theme;
               end;
            when 2 =>
               declare
                  Col : constant Natural := Alya.Randoms.Draw (G, 1, MC);
                  Row : constant Natural := Alya.Randoms.Draw (G, 1, MR);
                  Len : constant Natural := Alya.Randoms.Draw (G, 1, 12);
                  Text : String (1 .. Len);
               begin
                  for I in Text'Range loop
                     Text (I) :=
                       Character'Val (Alya.Randoms.Draw (G, 32, 126));
                  end loop;
                  S.Put_String (Text, Col, Row, Theme);
                  for I in Text'Range loop
                     exit when Col + I - 1 > MC;
                     Model_Char (Row, Col + I - 1) := Text (I);
                     Model_Style (Row, Col + I - 1) := Theme;
                  end loop;
               end;
            when 3 =>
               declare
                  Row : constant Natural := Alya.Randoms.Draw (G, 1, MR);
               begin
                  S.Fill_Row (Row, '-', Theme);
                  for C in 1 .. MC loop
                     Model_Char (Row, C) := '-';
                     Model_Style (Row, C) := Theme;
                  end loop;
               end;
            when 4 =>
               declare
                  Count : constant Natural := Alya.Randoms.Draw (G, 1, MR);
               begin
                  S.Scroll_Up (Count);
                  Model_Scroll (Count);
               end;
            when 5 =>
               if Alya.Randoms.Coin (G) then
                  Base := White_On_Black;
               else
                  Base := Black_On_White;
               end if;
               S.Set_Default (Base);
            when others =>
               S.Clear;
               Model_Char := [others => [others => ' ']];
               Model_Style := [others => [others => Base]];
         end case;
         if Step rem 4 = 0 or else Step = Ops then
            Sync (Step);
         end if;
      end loop;
   end Cells_Property;

   procedure Raster_Golden is
      F : Raster.Frame (128, 32);
      S : Cells.Screen (8, 2);
   begin
      Checks.Section ("raster golden");
      S.Put ('A', 1, 1, White_On_Black);
      F.Clear (Paper);
      F.Draw_Screen (S);
      declare
         Glyph : constant Alya.Font.Glyph_Rows := Alya.Font.Rows ('A');
      begin
         for GY in 0 .. 7 loop
            for GX in 0 .. 7 loop
               declare
                  Want : constant Rgb :=
                    (if Alya.Font.Bit (Glyph (GY + 1), GX)
                     then White_On_Black.Fg
                     else White_On_Black.Bg);
               begin
                  Checks.That
                    (F.Pixel (GX + 1, GY + 1) = Want,
                     "golden glyph pixel");
               end;
            end loop;
         end loop;
      end;
      for Y in 1 .. 16 loop
         for X in 9 .. 64 loop
            Checks.That
              (F.Pixel (X, Y) = White_On_Black.Bg, "screen bg inside grid");
         end loop;
      end loop;
      for Y in 17 .. 32 loop
         for X in 1 .. 128 loop
            Checks.That (F.Pixel (X, Y) = Paper, "clear kept below screen");
         end loop;
      end loop;
      for Y in 1 .. 16 loop
         for X in 65 .. 128 loop
            Checks.That (F.Pixel (X, Y) = Paper, "clear kept right of screen");
         end loop;
      end loop;
   end Raster_Golden;

   procedure Raster_Origin_And_Clip is
      F : aliased Raster.Frame (96, 24);
      S : Cells.Screen (16, 4);
   begin
      Checks.Section ("raster origin and clip");
      S.Put ('B', 1, 1, White_On_Black);
      F.Clear (Paper);
      F.Draw_Screen (S, Origin_X => 20, Origin_Y => 8);
      declare
         Glyph : constant Alya.Font.Glyph_Rows := Alya.Font.Rows ('B');
      begin
         for GY in 0 .. 7 loop
            for GX in 0 .. 7 loop
               declare
                  Want : constant Rgb :=
                    (if Alya.Font.Bit (Glyph (GY + 1), GX)
                     then White_On_Black.Fg
                     else White_On_Black.Bg);
               begin
                  Checks.That
                    (F.Pixel (20 + GX + 1, 8 + GY + 1) = Want,
                     "origin glyph pixel");
               end;
            end loop;
         end loop;
      end;
      Checks.That (F.Pixel (20, 9) = Paper, "left of origin intact");
      Checks.That
        (F.Pixel (29, 17) = White_On_Black.Bg, "next cell is bg");

      declare
         FC : Raster.Frame (12, 12);
         SC : Cells.Screen (2, 2);
         Glyph : constant Alya.Font.Glyph_Rows := Alya.Font.Rows ('B');
      begin
         SC.Put ('B', 1, 1, White_On_Black);
         FC.Clear (Paper);
         FC.Draw_Screen (SC, Origin_X => 8, Origin_Y => 8);
         for GY in 0 .. 7 loop
            for GX in 0 .. 7 loop
               declare
                  PX : constant Natural := 8 + GX + 1;
                  PY : constant Natural := 8 + GY + 1;
                  On : constant Boolean :=
                    Alya.Font.Bit (Glyph (GY + 1), GX);
               begin
                  if PX <= 12 and PY <= 12 then
                     Checks.That
                       (FC.Pixel (PX, PY)
                          = (if On then White_On_Black.Fg
                             else White_On_Black.Bg),
                        "clip inside pixel");
                  end if;
               end;
            end loop;
         end loop;
         for Y in 1 .. 8 loop
            for X in 1 .. 12 loop
               Checks.That (FC.Pixel (X, Y) = Paper, "clip clear above");
            end loop;
         end loop;
         for Y in 9 .. 12 loop
            for X in 1 .. 8 loop
               Checks.That (FC.Pixel (X, Y) = Paper, "clip clear left");
            end loop;
         end loop;
      end;
   end Raster_Origin_And_Clip;

   procedure Raster_Unsupported is
      F : Raster.Frame (16, 8);
      S : Cells.Screen (1, 1);
   begin
      Checks.Section ("raster unsupported glyph");
      S.Put (Character'Val (200), 1, 1, White_On_Black);
      F.Clear (Paper);
      F.Draw_Screen (S);
      for Y in 1 .. 8 loop
         for X in 1 .. 8 loop
            Checks.That
              (F.Pixel (X, Y) = White_On_Black.Bg, "unsupported is blank");
         end loop;
      end loop;
      for Y in 1 .. 8 loop
         for X in 9 .. 16 loop
            Checks.That (F.Pixel (X, Y) = Paper, "clear kept beside cell");
         end loop;
      end loop;
   end Raster_Unsupported;

   procedure Raster_Determinism is
      FA : Frame_Access := new Raster.Frame (64, 16);
      FB : Frame_Access := new Raster.Frame (64, 16);
      S  : Cells.Screen (8, 2);
   begin
      Checks.Section ("raster determinism");
      S.Put_String ("alya", 1, 1, Theme);
      S.Put_String ("rend", 3, 2, Theme);
      FA.Clear (Paper);
      FB.Clear (Paper);
      FA.Draw_Screen (S);
      FB.Draw_Screen (S);
      for Y in 1 .. 16 loop
         for X in 1 .. 64 loop
            Checks.That (FA.Pixel (X, Y) = FB.Pixel (X, Y),
              "identical pixels");
         end loop;
      end loop;
      Free_Frame (FA);
      Free_Frame (FB);
   end Raster_Determinism;

   procedure Frames_Timing is
      C : Alya.Frames.Counter;
   begin
      Checks.Section ("frames timing");
      Checks.Equal (Alya.Frames.Frames (C), 0, "no frames yet");
      Checks.Equal (Alya.Frames.Fps (C), 0, "no fps yet");
      Alya.Frames.Begin_Frame (C);
      delay 0.004;
      Alya.Frames.End_Frame (C);
      Checks.Equal (Alya.Frames.Frames (C), 1, "one frame counted");
      Checks.That (Alya.Frames.Last_Ms (C) >= 3.0, "last ms lower bound");
      Checks.That (Alya.Frames.Last_Ms (C) < 120.0, "last ms upper bound");
      Checks.That (Alya.Frames.Fps (C) > 0, "fps positive");
      Checks.Equal (Alya.Frames.Overlay_Text (C)'Length, 14, "overlay width");
      Checks.That
        (Alya.Frames.Overlay_Text (C) (1 .. 4) = "FPS ", "overlay prefix");
      for K in 1 .. 5 loop
         Alya.Frames.Begin_Frame (C);
         delay 0.001;
         Alya.Frames.End_Frame (C);
      end loop;
      Checks.Equal (Alya.Frames.Frames (C), 6, "frames accumulate");
   end Frames_Timing;

   procedure Raster_Throughput is
      FA  : Frame_Access := new Raster.Frame (1920, 1080);
      SA  : Screen_Access := new Cells.Screen (240, 135);
      G   : Alya.Randoms.Generator;
      T0, T1 : Ada.Calendar.Time;
   begin
      Checks.Section ("raster throughput");
      Alya.Randoms.Reset (G, Seed => 6_602);
      for R in 1 .. 135 loop
         for C in 1 .. 240 loop
            SA.Put
              (Character'Val (Alya.Randoms.Draw (G, 32, 126)), C, R, Theme);
         end loop;
      end loop;
      for K in 1 .. 5 loop
         T0 := Ada.Calendar.Clock;
         FA.Clear (Paper);
         FA.Draw_Screen (SA.all);
         T1 := Ada.Calendar.Clock;
         Ada.Text_IO.Put_Line
           ("frame 1080p" & Natural'Image (K) & " in"
            & Duration'Image ((T1 - T0) * 1_000.0) & " ms");
         Checks.That (T1 - T0 < 2.0, "1080p frame inside sanity budget");
      end loop;
      Free_Frame (FA);
      Free_Screen (SA);

      declare
         F4 : Frame_Access := new Raster.Frame (3840, 2160);
         S4 : Screen_Access := new Cells.Screen (480, 270);
      begin
         for R in 1 .. 270 loop
            for C in 1 .. 480 loop
               S4.Put
                 (Character'Val (Alya.Randoms.Draw (G, 32, 126)),
                  C, R, Theme);
            end loop;
         end loop;
         T0 := Ada.Calendar.Clock;
         F4.Clear (Paper);
         F4.Draw_Screen (S4.all);
         T1 := Ada.Calendar.Clock;
         Ada.Text_IO.Put_Line
           ("frame 4k in" & Duration'Image ((T1 - T0) * 1_000.0) & " ms");
         Checks.That (T1 - T0 < 10.0, "4k frame inside sanity budget");
         Free_Frame (F4);
         Free_Screen (S4);
      end;
   end Raster_Throughput;

begin
   Checks.Start ("alya render");
   Font_Coverage;
   Atlas_Mapping;
   Cells_Scripted;
   Cells_Property;
   Raster_Golden;
   Raster_Origin_And_Clip;
   Raster_Unsupported;
   Raster_Determinism;
   Frames_Timing;
   Raster_Throughput;
   Checks.Finish;
end Alya_Render_Tests;
