package body Alya.Frames is

   use type Ada.Real_Time.Time;

   use type Ada.Real_Time.Time_Span;

   procedure Begin_Frame (C : in out Counter) is
   begin
      C.Start_At := Ada.Real_Time.Clock;
   end Begin_Frame;

   procedure End_Frame (C : in out Counter) is
      Now  : constant Ada.Real_Time.Time := Ada.Real_Time.Clock;
      Span : constant Ada.Real_Time.Time_Span := Now - C.Start_At;
   begin
      C.Last := Span;
      C.History (C.Next_Out) := Span;
      C.Next_Out := C.Next_Out rem History_Len + 1;
      if C.Filled < History_Len then
         C.Filled := C.Filled + 1;
      end if;
      C.Total := C.Total + 1;
   end End_Frame;

   function Last_Ms (C : Counter) return Duration is
     (Ada.Real_Time.To_Duration (C.Last) * 1_000.0);

   function Fps (C : Counter) return Natural is
      Sum : Ada.Real_Time.Time_Span := Ada.Real_Time.Time_Span_Zero;
   begin
      if C.Filled = 0 then
         return 0;
      end if;
      for I in 1 .. C.Filled loop
         Sum := Sum + C.History (I);
      end loop;
      declare
         Avg_Ms : constant Duration :=
           Ada.Real_Time.To_Duration (Sum / Integer (C.Filled)) * 1_000.0;
      begin
         if Avg_Ms <= 0.0 then
            return 0;
         end if;
         return Natural'Min (Natural (1_000.0 / Avg_Ms), 9_999);
      end;
   end Fps;

   function Frames (C : Counter) return Natural is
     (C.Total);

   function Padded (V : Natural; Width : Positive) return String is
      Raw : constant String := Natural'Image (V);
   begin
      if Raw'Length >= Width then
         return Raw (Raw'Length - Width + 1 .. Raw'Length);
      end if;
      return [1 .. Width - Raw'Length => ' '] & Raw;
   end Padded;

   function Overlay_Text (C : Counter) return String is
      Rate  : constant Natural := Natural'Min (Fps (C), 9_999);
      Tenth : constant Natural :=
        Natural'Min (Natural (Last_Ms (C) * 10.0), 9_999);
      Whole : constant String := Padded (Tenth / 10, 3);
      Frac  : constant Character :=
        Character'Val (Character'Pos ('0') + Tenth rem 10);
   begin
      return "FPS " & Padded (Rate, 4) & " " & Whole & "." & Frac;
   end Overlay_Text;

end Alya.Frames;
