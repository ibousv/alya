package body Alya.Buffers is

   function Length (B : Buffer) return Natural is
     (B.Fill);

   function Cursor_Index (B : Buffer) return Natural is
     (B.Cursor);

   function Is_Empty (B : Buffer) return Boolean is
     (B.Fill = 0);

   function Char_At (B : Buffer; At_Index : Positive) return Character is
   begin
      if At_Index < B.Cursor then
         return B.Data (At_Index);
      else
         return B.Data (At_Index + B.Capacity - B.Fill);
      end if;
   end Char_At;

   function Contents (B : Buffer) return String is
      Result : String (1 .. B.Fill);
      Offset : constant Natural := B.Capacity - B.Fill;
   begin
      for I in 1 .. B.Fill loop
         if I < B.Cursor then
            Result (I) := B.Data (I);
         else
            Result (I) := B.Data (I + Offset);
         end if;
      end loop;
      return Result;
   end Contents;

   procedure Clear (B : in out Buffer) is
   begin
      B.Cursor := 1;
      B.Fill := 0;
   end Clear;

   procedure Move_To (B : in out Buffer; At_Index : Positive) is
      Offset : constant Natural := B.Capacity - B.Fill;
   begin
      if At_Index < B.Cursor then
         for I in reverse 0 .. B.Cursor - At_Index - 1 loop
            B.Data (At_Index + Offset + I) := B.Data (At_Index + I);
         end loop;
      elsif At_Index > B.Cursor then
         for I in 0 .. At_Index - B.Cursor - 1 loop
            B.Data (B.Cursor + I) := B.Data (B.Cursor + Offset + I);
         end loop;
      end if;
      B.Cursor := At_Index;
   end Move_To;

   procedure Insert_Char (B : in out Buffer; Item : Character) is
   begin
      if B.Fill >= B.Capacity then
         raise Capacity_Error;
      end if;
      B.Data (B.Cursor) := Item;
      B.Cursor := B.Cursor + 1;
      B.Fill := B.Fill + 1;
   end Insert_Char;

   procedure Insert (B : in out Buffer; Text : String) is
   begin
      for I in Text'Range loop
         B.Insert_Char (Text (I));
      end loop;
   end Insert;

   procedure Delete_Forward (B : in out Buffer; Count : Natural) is
   begin
      B.Fill := B.Fill - Count;
   end Delete_Forward;

   procedure Delete_Backward (B : in out Buffer; Count : Natural) is
   begin
      B.Cursor := B.Cursor - Count;
      B.Fill := B.Fill - Count;
   end Delete_Backward;

end Alya.Buffers;
