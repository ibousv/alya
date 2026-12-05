with Ada.Calendar;
with Ada.Command_Line;
with Ada.Text_IO;
with Alya;
with Alya.Buffers;

procedure Alya_Smoke is

   use type Ada.Calendar.Time;

   Max_Bytes : constant := 4_194_304;

   type Buffer_Access is access Alya.Buffers.Buffer;

   B    : constant Buffer_Access :=
     new Alya.Buffers.Buffer (Capacity => Max_Bytes);
   C    : Character;
   File : Ada.Text_IO.File_Type;
   T0, T1 : Ada.Calendar.Time;

begin
   if Ada.Command_Line.Argument_Count = 0 then
      Ada.Text_IO.Put_Line (Alya.Name & " " & Alya.Version & " smoke");
      B.Insert ("ALYA v" & Alya.Version & " gap buffer online");
      Ada.Text_IO.Put_Line (Alya.Buffers.Contents (B.all));
      Ada.Text_IO.Put_Line
        ("bytes" & Natural'Image (Alya.Buffers.Length (B.all)));
      return;
   end if;

   Ada.Text_IO.Open
     (File => File,
      Mode => Ada.Text_IO.In_File,
      Name => Ada.Command_Line.Argument (1));
   T0 := Ada.Calendar.Clock;
   while not Ada.Text_IO.End_Of_File (File) loop
      Ada.Text_IO.Get (File, C);
      B.Insert_Char (C);
   end loop;
   T1 := Ada.Calendar.Clock;
   Ada.Text_IO.Close (File);

   Ada.Text_IO.Put_Line
     ("loaded" & Natural'Image (Alya.Buffers.Length (B.all)) & " bytes in"
      & Duration'Image ((T1 - T0) * 1_000.0) & " ms");

   if Alya.Buffers.Length (B.all) > 0 then
      B.Move_To (1);
      B.Delete_Forward (1);
      Ada.Text_IO.Put_Line ("head delete ok");
      B.Move_To (1);
      B.Insert_Char ('A');
      Ada.Text_IO.Put_Line ("head insert ok");
   end if;

   if Alya.Buffers.Length (B.all) > 0 then
      B.Move_To (Alya.Buffers.Length (B.all) + 1);
      B.Delete_Backward (1);
      Ada.Text_IO.Put_Line ("tail delete ok");
   end if;

exception
   when Alya.Buffers.Capacity_Error =>
      if Ada.Text_IO.Is_Open (File) then
         Ada.Text_IO.Close (File);
      end if;
      Ada.Text_IO.Put_Line ("input exceeds smoke buffer capacity");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
end Alya_Smoke;
