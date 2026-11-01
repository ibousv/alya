package body Alya.Utf8 is

   function Continuation (B : Character) return Boolean is
     (B in Character'Val (16#80#) .. Character'Val (16#BF#));

   function Is_Valid (S : String) return Boolean is
      N : constant Natural := S'Length;
      I : Natural := 0;
      B : Character;
   begin
      while I < N loop
         B := S (S'First + I);
         if B <= Character'Val (16#7F#) then
            I := I + 1;
         elsif B in Character'Val (16#C2#) .. Character'Val (16#DF#) then
            if I + 1 >= N
              or else not Continuation (S (S'First + I + 1))
            then
               return False;
            end if;
            I := I + 2;
         elsif B = Character'Val (16#E0#) then
            if I + 2 >= N
              or else S (S'First + I + 1)
                        not in Character'Val (16#A0#) .. Character'Val (16#BF#)
              or else not Continuation (S (S'First + I + 2))
            then
               return False;
            end if;
            I := I + 3;
         elsif B in Character'Val (16#E1#) .. Character'Val (16#EC#) then
            if I + 2 >= N
              or else not Continuation (S (S'First + I + 1))
              or else not Continuation (S (S'First + I + 2))
            then
               return False;
            end if;
            I := I + 3;
         elsif B = Character'Val (16#ED#) then
            if I + 2 >= N
              or else S (S'First + I + 1)
                        not in Character'Val (16#80#) .. Character'Val (16#9F#)
              or else not Continuation (S (S'First + I + 2))
            then
               return False;
            end if;
            I := I + 3;
         elsif B in Character'Val (16#EE#) .. Character'Val (16#EF#) then
            if I + 2 >= N
              or else not Continuation (S (S'First + I + 1))
              or else not Continuation (S (S'First + I + 2))
            then
               return False;
            end if;
            I := I + 3;
         elsif B = Character'Val (16#F0#) then
            if I + 3 >= N
              or else S (S'First + I + 1)
                        not in Character'Val (16#90#) .. Character'Val (16#BF#)
              or else not Continuation (S (S'First + I + 2))
              or else not Continuation (S (S'First + I + 3))
            then
               return False;
            end if;
            I := I + 4;
         elsif B in Character'Val (16#F1#) .. Character'Val (16#F3#) then
            if I + 3 >= N
              or else not Continuation (S (S'First + I + 1))
              or else not Continuation (S (S'First + I + 2))
              or else not Continuation (S (S'First + I + 3))
            then
               return False;
            end if;
            I := I + 4;
         elsif B = Character'Val (16#F4#) then
            if I + 3 >= N
              or else S (S'First + I + 1)
                        not in Character'Val (16#80#) .. Character'Val (16#8F#)
              or else not Continuation (S (S'First + I + 2))
              or else not Continuation (S (S'First + I + 3))
            then
               return False;
            end if;
            I := I + 4;
         else
            return False;
         end if;
      end loop;
      return True;
   end Is_Valid;

   function Count (S : String) return Natural is
      N : constant Natural := S'Length;
      I : Natural := 0;
      K : Natural := 0;
      B : Character;
   begin
      while I < N loop
         B := S (S'First + I);
         if B <= Character'Val (16#7F#) then
            I := I + 1;
         elsif B <= Character'Val (16#DF#) then
            I := I + 2;
         elsif B <= Character'Val (16#EF#) then
            I := I + 3;
         else
            I := I + 4;
         end if;
         K := K + 1;
      end loop;
      return K;
   end Count;

end Alya.Utf8;
