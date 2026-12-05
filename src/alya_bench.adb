with Ada.Calendar;
with Ada.Command_Line;
with Ada.Text_IO;
with Ada.Unchecked_Deallocation;
with Alya;
with Alya.Buffers;
with Alya.Cells;
with Alya.Frames;
with Alya.Randoms;
with Alya.Raster;

procedure Alya_Bench is

   use Alya;
   use type Ada.Calendar.Time;

   type Frame_Access is access Raster.Frame;

   type Screen_Access is access Cells.Screen;

   type Buffer_Access is access Alya.Buffers.Buffer;

   procedure Free_Frame is new Ada.Unchecked_Deallocation
     (Raster.Frame, Frame_Access);

   procedure Free_Screen is new Ada.Unchecked_Deallocation
     (Cells.Screen, Screen_Access);

   procedure Free_Buffer is new Ada.Unchecked_Deallocation
     (Alya.Buffers.Buffer, Buffer_Access);

   Cols_4K : constant := 480;

   Rows_4K : constant := 270;

   Buf_Size : constant := 1_048_576;

   Cold_Runs : constant := 20;

   Scroll_Frames : constant := 300;

   Cold_Gate_Ms : constant := 100.0;

   Scroll_Gate_Ms : constant := 16.6;

   Ink : constant Alya.Cells.Rgb := (232, 235, 240);

   Paper : constant Alya.Cells.Rgb := (24, 28, 34);

   Theme : constant Alya.Cells.Style := (Fg => Ink, Bg => Paper);

   Overlay_Theme : constant Alya.Cells.Style :=
     (Fg => (16, 18, 22), Bg => (150, 200, 255));

   type Millis_Array is array (1 .. 400) of Duration;

   function Median (Samples : Millis_Array; Count : Natural) return Duration is
      Pool : Millis_Array := Samples;
      Slot : Duration;
   begin
      for I in 2 .. Count loop
         Slot := Pool (I);
         declare
            J : Natural := I;
         begin
            while J > 1 and then Pool (J - 1) > Slot loop
               Pool (J) := Pool (J - 1);
               J := J - 1;
            end loop;
            Pool (J) := Slot;
         end;
      end loop;
      return Pool ((Count + 1) / 2);
   end Median;

   function Img (D : Duration) return String is
      Tenth : constant Natural := Natural (D * 10.0);
   begin
      return Natural'Image (Tenth / 10) & "."
        & Character'Val (Character'Pos ('0') + Tenth rem 10);
   end Img;

   procedure Repage
     (S : in out Cells.Screen; B : in Alya.Buffers.Buffer; From_Line : Natural)
   is
      Len : constant Natural := Alya.Buffers.Length (B);
   begin
      for R in 1 .. S.Rows loop
         for C in 1 .. S.Cols loop
            declare
               Global : constant Natural :=
                 (From_Line + R - 1) * S.Cols + C;
               Idx : constant Natural :=
                 (if Len = 0 then 1 else ((Global - 1) rem Len) + 1);
            begin
               S.Put (Alya.Buffers.Char_At (B, Idx), C, R, Theme);
            end;
         end loop;
      end loop;
   end Repage;

   B : Buffer_Access := new Alya.Buffers.Buffer (Capacity => Buf_Size);

   Fill : Alya.Randoms.Generator;

   T0, T1 : Ada.Calendar.Time;

   Cold : Millis_Array := [others => 0.0];

   Scroll : Millis_Array := [others => 0.0];

   C : Alya.Frames.Counter;

begin
   Ada.Text_IO.Put_Line (Alya.Name & " " & Alya.Version & " bench");
   Alya.Randoms.Reset (Fill, Seed => 12_345_678);
   for I in 1 .. Buf_Size loop
      B.Insert_Char
        (Character'Val (Alya.Randoms.Draw (Fill, 32, 126)));
   end loop;
   Ada.Text_IO.Put_Line
     ("buffer" & Natural'Image (Buf_Size) & " bytes ready");

   for Run in 1 .. Cold_Runs loop
      declare
         SA : Screen_Access := new Cells.Screen (Cols => Cols_4K, Rows => Rows_4K);
         FA : Frame_Access := new Raster.Frame (Width => 3840, Height => 2160);
      begin
         T0 := Ada.Calendar.Clock;
         Repage (SA.all, B.all, (Run - 1) * Rows_4K);
         FA.Clear (Paper);
         FA.Draw_Screen (SA.all);
         T1 := Ada.Calendar.Clock;
         Free_Screen (SA);
         Free_Frame (FA);
         Cold (Run) := (T1 - T0) * 1_000.0;
      end;
   end loop;
   Ada.Text_IO.Put_Line
     ("cold first frame median" & Natural'Image (Cold_Runs) & " runs:"
      & Img (Median (Cold, Cold_Runs)) & " ms (gate <"
      & Img (Cold_Gate_Ms) & ")");

   declare
      SA : Screen_Access := new Cells.Screen (Cols => Cols_4K, Rows => Rows_4K);
      FA : Frame_Access := new Raster.Frame (Width => 3840, Height => 2160);
      Offset : Natural := 0;
      Worst : Duration := 0.0;
      Best : Duration := Duration'Last;
   begin
      Repage (SA.all, B.all, Offset);
      for K in 1 .. Scroll_Frames loop
         Alya.Frames.Begin_Frame (C);
         Offset := Offset + Rows_4K;
         Repage (SA.all, B.all, Offset);
         FA.Clear (Paper);
         SA.Put_String (Alya.Frames.Overlay_Text (C), Cols_4K - 15, 1, Overlay_Theme);
         FA.Draw_Screen (SA.all);
         Alya.Frames.End_Frame (C);
         Scroll (K) := Alya.Frames.Last_Ms (C);
         if Scroll (K) > Worst then
            Worst := Scroll (K);
         end if;
         if Scroll (K) < Best then
            Best := Scroll (K);
         end if;
      end loop;
      Ada.Text_IO.Put_Line
        ("scroll" & Natural'Image (Scroll_Frames) & " frames of 1 MiB at 4K:"
         & " min" & Img (Best) & " median" & Img (Median (Scroll, Scroll_Frames))
         & " max" & Img (Worst) & " ms," & " fps"
         & Natural'Image (Alya.Frames.Fps (C)) & " (gate <"
         & Img (Scroll_Gate_Ms) & ")");
      Free_Screen (SA);
      Free_Frame (FA);
   end;

   Free_Buffer (B);

   if Median (Cold, Cold_Runs) < Cold_Gate_Ms
     and then Median (Scroll, Scroll_Frames) < Scroll_Gate_Ms
   then
      Ada.Text_IO.Put_Line ("bench gates PASS");
   else
      Ada.Text_IO.Put_Line ("bench gates FAIL");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;

end Alya_Bench;
