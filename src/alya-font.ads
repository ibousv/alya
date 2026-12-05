with Interfaces;

package Alya.Font is

   pragma Pure (Alya.Font);

   First_Code : constant := 32;

   Last_Code : constant := 126;

   type Code_Range is range First_Code .. Last_Code;

   subtype Row_Bits is Interfaces.Unsigned_8;

   type Glyph_Rows is array (1 .. 8) of Row_Bits;

   function Supported (C : Character) return Boolean with
     Post => (if C in Character'Val (First_Code) .. Character'Val (Last_Code)
              then Supported'Result);

   function Rows (C : Code_Range) return Glyph_Rows;

   function Rows (C : Character) return Glyph_Rows with
     Pre => Supported (C);

   function Bit (Row : Row_Bits; Col : Natural) return Boolean with
     Pre => Col < 8;

end Alya.Font;
