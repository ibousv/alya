package body Alya.Randoms is

   use type Interfaces.Unsigned_64;

   Golden : constant Word := 16#9E37_79B9_7F4A_7C15#;

   procedure Splitmix (S : in out Word; Output : out Word) is
      Z : Word;
   begin
      S := S + Golden;
      Z := S;
      Z := (Z xor Interfaces.Shift_Right (Z, 30)) * 16#BF58_476D_1CE4_E5B9#;
      Z := (Z xor Interfaces.Shift_Right (Z, 27)) * 16#94D0_49BB_1331_11EB#;
      Z := Z xor Interfaces.Shift_Right (Z, 31);
      Output := Z;
   end Splitmix;

   procedure Reset (G : in out Generator; Seed : Word) is
      S : Word := Seed;
   begin
      for I in State_Array'Range loop
         Splitmix (S, G.State (I));
      end loop;
      if G.State = [1 .. State_Len => 0] then
         G.State := [16#A1#, 16#B2#, 16#C3#, 16#D4#];
      end if;
   end Reset;

   function Next (G : in out Generator) return Word is
      Result : constant Word := Interfaces.Rotate_Left (G.State (2) * 5, 7) * 9;
      T      : constant Word := Interfaces.Rotate_Left (G.State (2), 17);
   begin
      G.State (3) := G.State (3) xor G.State (1);
      G.State (4) := G.State (4) xor G.State (2);
      G.State (2) := G.State (2) xor G.State (3);
      G.State (1) := G.State (1) xor G.State (4);
      G.State (3) := G.State (3) xor T;
      G.State (4) := Interfaces.Rotate_Left (G.State (4), 45);
      return Result;
   end Next;

   function Draw (G : in out Generator; Lo : Natural; Hi : Natural) return Natural is
      Span         : constant Word := Word (Hi - Lo) + 1;
      Max_Accepted : constant Word := Word'Last - (Word'Last rem Span);
      X            : Word;
   begin
      loop
         X := Next (G);
         exit when X <= Max_Accepted;
      end loop;
      return Lo + Natural (X rem Span);
   end Draw;

   function Coin (G : in out Generator) return Boolean is
     (Draw (G, 0, 1) = 1);

end Alya.Randoms;
