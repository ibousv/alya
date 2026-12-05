with Interfaces;

package Alya.Cells is

   pragma Preelaborate (Alya.Cells);

   type Rgb is record
      R : Interfaces.Unsigned_8;
      G : Interfaces.Unsigned_8;
      B : Interfaces.Unsigned_8;
   end record;

   type Style is record
      Fg : Rgb;
      Bg : Rgb;
   end record;

   White_On_Black : constant Style :=
     (Fg => (255, 255, 255), Bg => (0, 0, 0));

   Black_On_White : constant Style :=
     (Fg => (0, 0, 0), Bg => (255, 255, 255));

   type Screen (Cols : Positive; Rows : Positive) is tagged limited private;

   function Default_Style (S : Screen) return Style;

   procedure Set_Default (S : in out Screen; With_Style : Style) with
     Post => Default_Style (S) = With_Style;

   procedure Clear (S : in out Screen);

   function Char_At (S : Screen; Col : Positive; Row : Positive) return Character with
     Pre => Col <= S.Cols and Row <= S.Rows;

   function Style_At (S : Screen; Col : Positive; Row : Positive) return Style with
     Pre => Col <= S.Cols and Row <= S.Rows;

   procedure Put
     (S : in out Screen; Item : Character; Col : Positive; Row : Positive;
      With_Style : Style)
   with
     Pre => Col <= S.Cols and Row <= S.Rows;

   procedure Put_String
     (S : in out Screen; Text : String; At_Col : Positive; At_Row : Positive;
      With_Style : Style)
   with
     Pre => At_Row <= S.Rows;

   procedure Fill_Row
     (S : in out Screen; Row : Positive; Item : Character; With_Style : Style)
   with
     Pre => Row <= S.Rows;

   procedure Scroll_Up (S : in out Screen; Count : Positive) with
     Pre => Count <= S.Rows;

private

   type Cell is record
      Ch    : Character := ' ';
      Paint : Style := White_On_Black;
   end record;

   type Cell_Grid is array (Positive range <>, Positive range <>) of Cell;

   type Screen (Cols : Positive; Rows : Positive) is tagged limited record
      Grid : Cell_Grid (1 .. Rows, 1 .. Cols);
      Base : Style := White_On_Black;
   end record;

end Alya.Cells;
