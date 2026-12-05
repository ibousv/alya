package body Alya.Cells is

   function Default_Style (S : Screen) return Style is
     (S.Base);

   procedure Set_Default (S : in out Screen; With_Style : Style) is
   begin
      S.Base := With_Style;
   end Set_Default;

   procedure Clear (S : in out Screen) is
   begin
      for R in 1 .. S.Rows loop
         for X in 1 .. S.Cols loop
            S.Grid (R, X) := (Ch => ' ', Paint => S.Base);
         end loop;
      end loop;
   end Clear;

   function Char_At (S : Screen; Col : Positive; Row : Positive) return Character is
     (S.Grid (Row, Col).Ch);

   function Style_At (S : Screen; Col : Positive; Row : Positive) return Style is
     (S.Grid (Row, Col).Paint);

   procedure Put
     (S : in out Screen; Item : Character; Col : Positive; Row : Positive;
      With_Style : Style)
   is
   begin
      S.Grid (Row, Col) := (Ch => Item, Paint => With_Style);
   end Put;

   procedure Put_String
     (S : in out Screen; Text : String; At_Col : Positive; At_Row : Positive;
      With_Style : Style)
   is
      Col : Positive := At_Col;
   begin
      for I in Text'Range loop
         if Col > S.Cols then
            exit;
         end if;
         S.Put (Text (I), Col, At_Row, With_Style);
         Col := Col + 1;
      end loop;
   end Put_String;

   procedure Fill_Row
     (S : in out Screen; Row : Positive; Item : Character; With_Style : Style)
   is
   begin
      for X in 1 .. S.Cols loop
         S.Grid (Row, X) := (Ch => Item, Paint => With_Style);
      end loop;
   end Fill_Row;

   procedure Scroll_Up (S : in out Screen; Count : Positive) is
   begin
      for R in 1 .. S.Rows - Count loop
         for X in 1 .. S.Cols loop
            S.Grid (R, X) := S.Grid (R + Count, X);
         end loop;
      end loop;
      for R in S.Rows - Count + 1 .. S.Rows loop
         for X in 1 .. S.Cols loop
            S.Grid (R, X) := (Ch => ' ', Paint => S.Base);
         end loop;
      end loop;
   end Scroll_Up;

end Alya.Cells;
