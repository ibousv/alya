package Alya.Buffers is

   pragma Preelaborate (Alya.Buffers);

   Capacity_Error : exception;

   type Buffer (Capacity : Natural) is tagged limited private;

   function Length (B : Buffer) return Natural with
     Post => Length'Result <= B.Capacity;

   function Cursor_Index (B : Buffer) return Natural with
     Post => Cursor_Index'Result in 1 .. Length (B) + 1;

   function Is_Empty (B : Buffer) return Boolean with
     Post => Is_Empty'Result = (Length (B) = 0);

   function Char_At (B : Buffer; At_Index : Positive) return Character with
     Pre => At_Index <= Length (B);

   function Contents (B : Buffer) return String with
     Post => Contents'Result'Length = Length (B);

   procedure Clear (B : in out Buffer) with
     Post => Length (B) = 0 and Cursor_Index (B) = 1;

   procedure Move_To (B : in out Buffer; At_Index : Positive) with
     Pre  => At_Index <= Length (B) + 1,
     Post => Cursor_Index (B) = At_Index
       and Length (B) = Length (B)'Old;

   procedure Insert_Char (B : in out Buffer; Item : Character) with
     Post => Length (B) = Length (B)'Old + 1
       and Cursor_Index (B) = Cursor_Index (B)'Old + 1;

   procedure Insert (B : in out Buffer; Text : String) with
     Pre  => Length (B) + Text'Length <= B.Capacity,
     Post => Length (B) = Length (B)'Old + Text'Length;

   procedure Delete_Forward (B : in out Buffer; Count : Natural) with
     Pre  => Cursor_Index (B) + Count <= Length (B) + 1,
     Post => Length (B) = Length (B)'Old - Count
       and Cursor_Index (B) = Cursor_Index (B)'Old;

   procedure Delete_Backward (B : in out Buffer; Count : Natural) with
     Pre  => Count < Cursor_Index (B),
     Post => Length (B) = Length (B)'Old - Count
       and Cursor_Index (B) = Cursor_Index (B)'Old - Count;

private

   type Char_Array is array (Positive range <>) of Character;

   type Buffer (Capacity : Natural) is tagged limited record
      Data   : Char_Array (1 .. Capacity);
      Cursor : Natural := 1;
      Fill   : Natural := 0;
   end record;

end Alya.Buffers;
