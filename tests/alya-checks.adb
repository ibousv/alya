with Ada.Command_Line;
with Ada.Text_IO;

package body Alya.Checks is

   Passed : Natural := 0;
   Failed : Natural := 0;

   procedure Start (Suite_Name : String) is
   begin
      Ada.Text_IO.Put_Line ("suite " & Suite_Name);
   end Start;

   procedure Section (Name : String) is
   begin
      Ada.Text_IO.Put_Line ("case " & Name);
   end Section;

   procedure That (Condition : Boolean; Label : String) is
   begin
      if Condition then
         Passed := Passed + 1;
      else
         Failed := Failed + 1;
         Ada.Text_IO.Put_Line ("FAIL " & Label);
      end if;
   end That;

   procedure Equal (Actual : String; Expected : String; Label : String) is
   begin
      That (Actual = Expected,
            Label
            & " got """ & Actual
            & """ want """ & Expected & """");
   end Equal;

   procedure Equal (Actual : Character; Expected : Character; Label : String) is
   begin
      That (Actual = Expected,
            Label
            & " got '" & Actual
            & "' want '" & Expected & "'");
   end Equal;

   procedure Equal (Actual : Natural; Expected : Natural; Label : String) is
   begin
      That (Actual = Expected,
            Label
            & " got" & Natural'Image (Actual)
            & " want" & Natural'Image (Expected));
   end Equal;

   procedure Finish is
      use Ada.Command_Line;
   begin
      Ada.Text_IO.Put_Line
        ("passed" & Natural'Image (Passed)
         & " failed" & Natural'Image (Failed));
      if Failed = 0 then
         Set_Exit_Status (Success);
      else
         Set_Exit_Status (Failure);
      end if;
   end Finish;

end Alya.Checks;
