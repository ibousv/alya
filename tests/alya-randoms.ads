with Interfaces;

package Alya.Randoms is

   pragma Pure (Alya.Randoms);

   subtype Word is Interfaces.Unsigned_64;

   type Generator is limited private;

   procedure Reset (G : in out Generator; Seed : Word);

   function Next (G : in out Generator) return Word;

   function Draw (G : in out Generator; Lo : Natural; Hi : Natural) return Natural with
     Pre => Lo <= Hi;

   function Coin (G : in out Generator) return Boolean;

private

   State_Len : constant := 4;

   type State_Array is array (1 .. State_Len) of Word;

   type Generator is record
      State : State_Array := [others => 0];
   end record;

end Alya.Randoms;
