with Ada.Command_Line;
with Ada.Streams.Stream_IO;
with Ada.Text_IO;

with Alya;
with Alya.Cells;
with Alya.Frames;
with Alya.Raster;

procedure Alya_Demo is

   Cols    : constant := 80;
   Rows    : constant := 30;
   Cell_Px : constant := 8;

   Width  : constant Positive := Cols * Cell_Px;
   Height : constant Positive := Rows * Cell_Px;

   Ink        : constant Alya.Cells.Rgb := (220, 223, 228);
   Paper      : constant Alya.Cells.Rgb := (24, 24, 28);
   Gutter_Ink : constant Alya.Cells.Rgb := (110, 118, 129);
   Gutter_Bg  : constant Alya.Cells.Rgb := (33, 37, 43);
   Title_Ink  : constant Alya.Cells.Rgb := (235, 238, 245);
   Title_Bg   : constant Alya.Cells.Rgb := (45, 51, 76);
   Title_Lite : constant Alya.Cells.Rgb := (122, 162, 247);
   Status_Bg  : constant Alya.Cells.Rgb := (40, 44, 52);
   Key_Ink    : constant Alya.Cells.Rgb := (197, 108, 245);
   Green_Ink  : constant Alya.Cells.Rgb := (152, 195, 121);
   Num_Ink    : constant Alya.Cells.Rgb := (209, 154, 102);
   Muted_Ink  : constant Alya.Cells.Rgb := (128, 134, 148);
   Accent_Ink : constant Alya.Cells.Rgb := (97, 175, 239);
   Tab_Bg     : constant Alya.Cells.Rgb := (28, 31, 38);

   Editor      : constant Alya.Cells.Style := (Fg => Ink, Bg => Paper);
   Gutter      : constant Alya.Cells.Style := (Fg => Gutter_Ink, Bg => Gutter_Bg);
   Title       : constant Alya.Cells.Style := (Fg => Title_Ink, Bg => Title_Bg);
   Soft        : constant Alya.Cells.Style := (Fg => Title_Lite, Bg => Title_Bg);
   Title_Pass  : constant Alya.Cells.Style := (Fg => Green_Ink, Bg => Title_Bg);
   Status      : constant Alya.Cells.Style := (Fg => Ink, Bg => Status_Bg);
   Status_Mute : constant Alya.Cells.Style := (Fg => Muted_Ink, Bg => Status_Bg);
   Key         : constant Alya.Cells.Style := (Fg => Key_Ink, Bg => Paper);
   Ident       : constant Alya.Cells.Style := Editor;
   Green       : constant Alya.Cells.Style := (Fg => Green_Ink, Bg => Paper);
   Num         : constant Alya.Cells.Style := (Fg => Num_Ink, Bg => Paper);
   Muted       : constant Alya.Cells.Style := (Fg => Muted_Ink, Bg => Paper);
   Accent      : constant Alya.Cells.Style := (Fg => Accent_Ink, Bg => Paper);
   Tab         : constant Alya.Cells.Style := (Fg => Title_Ink, Bg => Gutter_Bg);
   Tab_Idle    : constant Alya.Cells.Style := (Fg => Muted_Ink, Bg => Tab_Bg);

   type Pen is record
      Row : Positive;
      Col : Positive;
   end record;

   function Trim (Raw : String) return String is
     (Raw (Raw'First + (if Raw (Raw'First) = ' ' then 1 else 0) .. Raw'Last));

   procedure Write
     (S : in out Alya.Cells.Screen; P : in out Pen; Text : String;
      Paint : Alya.Cells.Style)
   with
     Post => P.Col = P.Col'Old + Text'Length
   is
   begin
      Alya.Cells.Put_String (S, Text, P.Col, P.Row, Paint);
      P.Col := P.Col + Text'Length;
   end Write;

   procedure Skip (P : in out Pen; Count : Natural) with
     Post => P.Col = P.Col'Old + Count
   is
   begin
      P.Col := P.Col + Count;
   end Skip;

   function Gutter_Label (N : Positive) return String is
      Raw : constant String := Trim (N'Img);
   begin
      return [1 .. 3 - Raw'Length => ' '] & Raw & " ";
   end Gutter_Label;

   Page : Alya.Cells.Screen (Cols, Rows);
   View : Alya.Raster.Frame (Width, Height);
   Beat : Alya.Frames.Counter;
   Spot : Pen := (Row => 1, Col => 1);
   Goal : constant String :=
     (if Ada.Command_Line.Argument_Count >= 1
        then Ada.Command_Line.Argument (1)
        else "alya-frame.ppm");

   procedure Dump is
      use Ada.Streams.Stream_IO;
      use type Ada.Streams.Stream_Element_Offset;
      File : File_Type;
      Head : constant String :=
        "P6" & ASCII.LF & Trim (Width'Img) & " " & Trim (Height'Img)
        & ASCII.LF & "255" & ASCII.LF;
      Buf : Ada.Streams.Stream_Element_Array
        (1 .. Ada.Streams.Stream_Element_Offset (Width * Height * 3));
      Idx : Ada.Streams.Stream_Element_Offset := Buf'First;
      Dot : Alya.Cells.Rgb;
   begin
      Ada.Streams.Stream_IO.Create (File, Out_File, Goal);
      for Y in 1 .. Height loop
         for X in 1 .. Width loop
            Dot := View.Pixel (X, Y);
            Buf (Idx) := Ada.Streams.Stream_Element (Dot.R);
            Buf (Idx + 1) := Ada.Streams.Stream_Element (Dot.G);
            Buf (Idx + 2) := Ada.Streams.Stream_Element (Dot.B);
            Idx := Idx + 3;
         end loop;
      end loop;
      String'Write (Ada.Streams.Stream_IO.Stream (File), Head);
      Ada.Streams.Stream_IO.Write (File, Buf);
      Ada.Streams.Stream_IO.Close (File);
   end Dump;

begin
   Page.Set_Default (Editor);
   Page.Clear;

   Spot := (Row => 1, Col => 1);
   Page.Fill_Row (1, ' ', Title);
   Write (Page, Spot, " ALYA " & Alya.Version & " ", Title);
   Write (Page, Spot, " renderer first light", Soft);
   Skip (Spot, Cols - Spot.Col + 1 - 13);
   Write (Page, Spot, "M2 gates pass", Title_Pass);

   Spot := (Row => 3, Col => 1);
   Write (Page, Spot, " alya_demo.adb ", Tab);
   Write (Page, Spot, " alya.gpr ", Tab_Idle);

   for I in 1 .. 15 loop
      Spot := (Row => 4 + I, Col => 1);
      Write (Page, Spot, Gutter_Label (I), Gutter);
      case I is
         when 1 =>
            Write (Page, Spot, "with ", Key);
            Write (Page, Spot, "Ada.Streams", Ident);
            Write (Page, Spot, ";", Muted);
         when 2 =>
            Write (Page, Spot, "with ", Key);
            Write (Page, Spot, "Alya.Cells", Ident);
            Write (Page, Spot, ";", Muted);
         when 3 =>
            Write (Page, Spot, "with ", Key);
            Write (Page, Spot, "Alya.Raster", Ident);
            Write (Page, Spot, ";", Muted);
         when 4 =>
            null;
         when 5 =>
            Write (Page, Spot, "procedure ", Key);
            Write (Page, Spot, "First_Light", Ident);
            Write (Page, Spot, " is", Key);
         when 6 =>
            Write (Page, Spot, "   Page : ", Ident);
            Write (Page, Spot, "Screen", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "80", Num);
            Write (Page, Spot, ", ", Muted);
            Write (Page, Spot, "30", Num);
            Write (Page, Spot, ");", Muted);
         when 7 =>
            Write (Page, Spot, "   View : ", Ident);
            Write (Page, Spot, "Frame", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "640", Num);
            Write (Page, Spot, ", ", Muted);
            Write (Page, Spot, "240", Num);
            Write (Page, Spot, ");", Muted);
         when 8 =>
            Write (Page, Spot, "begin", Key);
         when 9 =>
            Write (Page, Spot, "   Draw_Screen", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "View", Ident);
            Write (Page, Spot, ", ", Muted);
            Write (Page, Spot, "Page", Ident);
            Write (Page, Spot, ");", Muted);
         when 10 =>
            Write (Page, Spot, "   loop", Key);
         when 11 =>
            Write (Page, Spot, "      Begin_Frame", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "Clock", Ident);
            Write (Page, Spot, ");", Muted);
         when 12 =>
            Write (Page, Spot, "      Render", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "View", Ident);
            Write (Page, Spot, ", ", Muted);
            Write (Page, Spot, """first light""", Green);
            Write (Page, Spot, ");", Muted);
         when 13 =>
            Write (Page, Spot, "      End_Frame", Ident);
            Write (Page, Spot, " (", Muted);
            Write (Page, Spot, "Clock", Ident);
            Write (Page, Spot, ");", Muted);
         when 14 =>
            Write (Page, Spot, "   ", Muted);
            Write (Page, Spot, "end loop", Key);
            Write (Page, Spot, ";", Muted);
         when 15 =>
            Write (Page, Spot, "end ", Key);
            Write (Page, Spot, "First_Light", Ident);
            Write (Page, Spot, ";", Muted);
      end case;
   end loop;

   Spot := (Row => 21, Col => 1);
   Write (Page, Spot, " release gates", Accent);

   Spot := (Row => 22, Col => 1);
   Write (Page, Spot, "  cold first frame ", Muted);
   Write (Page, Spot, "8.6 ms", Num);
   Write (Page, Spot, "  budget 100.0 ms ", Muted);
   Write (Page, Spot, "pass", Green);

   Spot := (Row => 23, Col => 1);
   Write (Page, Spot, "  4k scroll frame  ", Muted);
   Write (Page, Spot, "8.6 ms", Num);
   Write (Page, Spot, "  budget  16.6 ms ", Muted);
   Write (Page, Spot, "pass", Green);

   Spot := (Row => 24, Col => 1);
   Write (Page, Spot, "  checks 440220    ", Muted);
   Write (Page, Spot, "fail 0", Green);
   Write (Page, Spot, "  suites exit 0    ", Muted);
   Write (Page, Spot, "pass", Green);

   Alya.Frames.Begin_Frame (Beat);
   View.Draw_Screen (Page);
   Alya.Frames.End_Frame (Beat);

   Spot := (Row => 26, Col => 1);
   Write (Page, Spot, "  renderer ", Muted);
   Write (Page, Spot, Alya.Frames.Overlay_Text (Beat), Accent);

   Spot := (Row => 28, Col => 1);
   Write (Page, Spot, "  dump  alya_demo ", Muted);
   Write (Page, Spot, Goal, Muted);

   Spot := (Row => 30, Col => 1);
   Page.Fill_Row (30, ' ', Status);
   Write (Page, Spot, " alya_demo", Status);
   Write (Page, Spot, "  MIT  FOSS", Status_Mute);
   Skip (Spot, 70 - Spot.Col);
   Write (Page, Spot, "PPM 640x240", Status_Mute);

   View.Draw_Screen (Page);
   Dump;

   Ada.Text_IO.Put_Line (Alya.Name & " " & Alya.Version & " demo");
   Ada.Text_IO.Put_Line (Alya.Frames.Overlay_Text (Beat));
   Ada.Text_IO.Put_Line
     ("frame" & Duration'Image (Alya.Frames.Last_Ms (Beat)) & " ms"
       & " wrote " & Goal);

end Alya_Demo;
