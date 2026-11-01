with Ada.Calendar;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Alya.Buffers;
with Alya.Checks;
with Alya.Randoms;
with Alya.Utf8;

procedure Alya_Tests is

   use Ada.Strings.Unbounded;
   use Alya;
   use type Ada.Calendar.Time;

   procedure Append_Scalar (Into : in out Unbounded_String; V : Natural) is
   begin
      if V <= 16#7F# then
         Append (Into, [1 => Character'Val (V)]);
      elsif V <= 16#7FF# then
         Append (Into, [1 => Character'Val (16#C0# + V / 64)]);
         Append (Into, [1 => Character'Val (16#80# + V rem 64)]);
      elsif V <= 16#FFFF# then
         Append (Into, [1 => Character'Val (16#E0# + V / 4096)]);
         Append (Into, [1 => Character'Val (16#80# + (V / 64) rem 64)]);
         Append (Into, [1 => Character'Val (16#80# + V rem 64)]);
      else
         Append (Into, [1 => Character'Val (16#F0# + V / 262_144)]);
         Append (Into, [1 => Character'Val (16#80# + (V / 4_096) rem 64)]);
         Append (Into, [1 => Character'Val (16#80# + (V / 64) rem 64)]);
         Append (Into, [1 => Character'Val (16#80# + V rem 64)]);
      end if;
   end Append_Scalar;

   procedure Initial_State is
      B : Alya.Buffers.Buffer (Capacity => 128);
   begin
      Checks.Section ("initial state");
      Checks.Equal (B.Length, 0, "empty buffer length");
      Checks.Equal (B.Cursor_Index, 1, "empty buffer cursor");
      Checks.Equal (B.Contents, "", "empty buffer contents");
      Checks.That (B.Is_Empty, "empty buffer reports empty");
   end Initial_State;

   procedure Scripted_Edits is
      B : Alya.Buffers.Buffer (Capacity => 128);
   begin
      Checks.Section ("scripted edits");
      B.Insert ("Hello");
      Checks.Equal (B.Contents, "Hello", "insert at empty");
      Checks.Equal (B.Cursor_Index, 6, "cursor after insert");
      B.Insert (" world");
      Checks.Equal (B.Contents, "Hello world", "append at end");
      B.Move_To (6);
      Checks.Equal (B.Cursor_Index, 6, "move to middle");
      B.Insert (",");
      Checks.Equal (B.Contents, "Hello, world", "insert at middle");
      B.Move_To (1);
      Checks.Equal (B.Contents, "Hello, world", "contents stable after move");
      Checks.Equal (B.Cursor_Index, 1, "cursor at start after move");
      B.Delete_Forward (5);
      Checks.Equal (B.Contents, ", world", "delete forward from start");
      Checks.Equal (B.Cursor_Index, 1, "cursor stable after delete forward");
      B.Move_To (B.Length + 1);
      B.Delete_Backward (1);
      Checks.Equal (B.Contents, ", worl", "delete backward at end");
      B.Clear;
      Checks.Equal (B.Contents, "", "clear empties buffer");
      Checks.Equal (B.Cursor_Index, 1, "clear resets cursor");
      B.Insert ("reuse");
      Checks.Equal (B.Contents, "reuse", "buffer reusable after clear");
   end Scripted_Edits;

   procedure Gap_Boundary is
      B   : Alya.Buffers.Buffer (Capacity => 32);
      Src : constant String := "abcdef";
   begin
      Checks.Section ("gap boundaries");
      for Round in 1 .. 4 loop
         B.Clear;
         B.Insert ("abcdef");
         for K in 1 .. 7 loop
            B.Move_To (K);
            Checks.Equal (B.Contents, "abcdef", "contents across gap");
            Checks.Equal (B.Cursor_Index, K, "cursor position");
            B.Insert_Char ('X');
            declare
               Expected : constant String :=
                 Src (1 .. K - 1) & 'X' & Src (K .. 6);
            begin
               Checks.Equal (B.Contents, Expected, "insert at position");
            end;
            B.Delete_Backward (1);
            Checks.Equal (B.Contents, "abcdef", "delete restores");
         end loop;
      end loop;
      declare
         T : Alya.Buffers.Buffer (Capacity => 7);
      begin
         T.Insert ("abcdef");
         T.Insert_Char ('X');
         Checks.Equal (T.Contents, "abcdefX", "full capacity reached");
         Checks.Equal (T.Length, 7, "length at capacity");
         Checks.Equal (T.Cursor_Index, 8, "cursor at capacity end");
      end;
      declare
         Z : Alya.Buffers.Buffer (Capacity => 0);
      begin
         Checks.Equal (Z.Length, 0, "zero capacity buffer is empty");
         Checks.That (Z.Is_Empty, "zero capacity reports empty");
      end;
      declare
         T2 : Alya.Buffers.Buffer (Capacity => 4);
      begin
         T2.Insert ("abcd");
         begin
            T2.Insert_Char ('e');
            Checks.That (False, "insert past capacity must raise");
         exception
            when Alya.Buffers.Capacity_Error =>
               Checks.That (True, "insert past capacity raises");
         end;
         Checks.Equal (T2.Contents, "abcd", "state intact after refused insert");
         Checks.Equal (T2.Cursor_Index, 5, "cursor intact after refused insert");
      end;
   end Gap_Boundary;

   procedure Property_Model is
      G     : Alya.Randoms.Generator;
      B     : Alya.Buffers.Buffer (Capacity => 1024);
      Model : Unbounded_String;
      M_Cursor : Natural := 1;
      Ops   : constant := 30_000;
      Full_Contents_Every : constant := 16;
   begin
      Checks.Section ("property model");
      Alya.Randoms.Reset (G, Seed => 867_5309);
      for Step in 1 .. Ops loop
         case Alya.Randoms.Draw (G, 0, 9) is
            when 0 .. 2 =>
               declare
                  Target : constant Natural :=
                    Alya.Randoms.Draw (G, 1, Length (Model) + 1);
               begin
                  B.Move_To (Target);
                  M_Cursor := Target;
               end;
            when 3 .. 6 =>
               if B.Length < B.Capacity then
                  declare
                     C : constant Character :=
                       Character'Val (Alya.Randoms.Draw (G, 32, 126));
                  begin
                     B.Insert_Char (C);
                     Insert (Model, M_Cursor, "" & C);
                     M_Cursor := M_Cursor + 1;
                  end;
               end if;
            when 7 =>
               declare
                  Max_Delete : constant Natural :=
                    Length (Model) - (M_Cursor - 1);
               begin
                  if Max_Delete > 0 then
                     declare
                        N : constant Natural :=
                          Alya.Randoms.Draw (G, 1, Max_Delete);
                     begin
                        B.Delete_Forward (N);
                        Delete (Model, M_Cursor, M_Cursor + N - 1);
                     end;
                  end if;
               end;
            when others =>
               if M_Cursor > 1 then
                  declare
                     N : constant Natural :=
                       Alya.Randoms.Draw (G, 1, M_Cursor - 1);
                  begin
                     B.Delete_Backward (N);
                     Delete (Model, M_Cursor - N, M_Cursor - 1);
                     M_Cursor := M_Cursor - N;
                  end;
               end if;
         end case;
         Checks.Equal (B.Length, Length (Model), "model length sync");
         Checks.Equal (B.Cursor_Index, M_Cursor, "model cursor sync");
         if Step rem Full_Contents_Every = 0 then
            Checks.Equal (B.Contents, To_String (Model), "model contents sync");
         end if;
      end loop;
      Checks.Equal (B.Contents, To_String (Model), "final contents sync");
   end Property_Model;

   procedure Utf8_Vectors is
      Del_Byte : constant String := "" & Character'Val (16#7F#);
      Two_Byte : constant String :=
        "" & Character'Val (16#C3#) & Character'Val (16#A9#);
      Euro : constant String :=
        "" & Character'Val (16#E2#) & Character'Val (16#82#)
          & Character'Val (16#AC#);
      Emoji : constant String :=
        "" & Character'Val (16#F0#) & Character'Val (16#9F#)
          & Character'Val (16#98#) & Character'Val (16#80#);
      Trunc_2 : constant String := "" & Character'Val (16#C3#);
      Lone_Cont : constant String := "" & Character'Val (16#80#);
      Overlong_Nul : constant String :=
        "" & Character'Val (16#C0#) & Character'Val (16#80#);
      Bad_Lead : constant String :=
        "" & Character'Val (16#C1#) & Character'Val (16#9A#);
      Surrogate : constant String :=
        "" & Character'Val (16#ED#) & Character'Val (16#A0#)
          & Character'Val (16#80#);
      Overlong_3 : constant String :=
        "" & Character'Val (16#E0#) & Character'Val (16#80#)
          & Character'Val (16#80#);
      Beyond_Max : constant String :=
        "" & Character'Val (16#F4#) & Character'Val (16#90#)
          & Character'Val (16#80#) & Character'Val (16#80#);
      Lead_F5 : constant String :=
        "" & Character'Val (16#F5#) & Character'Val (16#80#)
          & Character'Val (16#80#) & Character'Val (16#80#);
      Trunc_4 : constant String :=
        "" & Character'Val (16#F0#) & Character'Val (16#9F#)
          & Character'Val (16#98#);
   begin
      Checks.Section ("utf8 vectors");
      Checks.That (Alya.Utf8.Is_Valid (""), "empty string valid");
      Checks.That (Alya.Utf8.Is_Valid ("hello"), "ascii valid");
      Checks.That (Alya.Utf8.Is_Valid (Del_Byte), "del byte valid");
      Checks.That (Alya.Utf8.Is_Valid (Two_Byte), "two byte valid");
      Checks.That (Alya.Utf8.Is_Valid (Euro), "three byte valid");
      Checks.That (Alya.Utf8.Is_Valid (Emoji), "four byte valid");
      Checks.That (Alya.Utf8.Is_Valid ("a" & Two_Byte & Euro & Emoji),
                   "mixed valid");
      Checks.Equal (Alya.Utf8.Count ("a" & Two_Byte & Euro & Emoji), 4,
                    "mixed count");
      Checks.Equal (Alya.Utf8.Count (""), 0, "empty count");
      Checks.Equal (Alya.Utf8.Count (Emoji), 1, "emoji count");
      Checks.That (not Alya.Utf8.Is_Valid (Trunc_2),
                   "truncated two byte invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Lone_Cont),
                   "lone continuation invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Overlong_Nul),
                   "overlong nul invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Bad_Lead), "c1 lead invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Surrogate), "surrogate invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Overlong_3),
                   "overlong three byte invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Beyond_Max), "beyond max invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Lead_F5), "f5 lead invalid");
      Checks.That (not Alya.Utf8.Is_Valid (Trunc_4),
                   "truncated four byte invalid");
   end Utf8_Vectors;

   procedure Utf8_Property is
      G     : Alya.Randoms.Generator;
      Model : Unbounded_String;
      Scalars : Natural;
      Rounds : constant := 12;
      Per_Round : constant := 256;
   begin
      Checks.Section ("utf8 property");
      Alya.Randoms.Reset (G, Seed => 424_242);
      for R in 1 .. Rounds loop
         Model := Null_Unbounded_String;
         Scalars := 0;
         for I in 1 .. Per_Round loop
            declare
               V : Natural;
            begin
               case Alya.Randoms.Draw (G, 0, 3) is
                  when 0 =>
                     V := Alya.Randoms.Draw (G, 32, 126);
                  when 1 =>
                     V := Alya.Randoms.Draw (G, 16#80#, 16#7FF#);
                  when 2 =>
                     if Alya.Randoms.Coin (G) then
                        V := Alya.Randoms.Draw (G, 16#800#, 16#D7FF#);
                     else
                        V := Alya.Randoms.Draw (G, 16#E000#, 16#FFFF#);
                     end if;
                  when others =>
                     V := Alya.Randoms.Draw (G, 16#10000#, 16#10FFFF#);
               end case;
               Append_Scalar (Model, V);
               Scalars := Scalars + 1;
            end;
         end loop;
         declare
            S : constant String := To_String (Model);
         begin
            Checks.That (Alya.Utf8.Is_Valid (S), "generated text valid");
            Checks.Equal (Alya.Utf8.Count (S), Scalars, "generated count");
         end;
      end loop;
   end Utf8_Property;

   procedure Buffer_Utf8_Integration is
      G     : Alya.Randoms.Generator;
      B     : Alya.Buffers.Buffer (Capacity => 8192);
      Model : Unbounded_String;
   begin
      Checks.Section ("buffer utf8 integration");
      Alya.Randoms.Reset (G, Seed => 20_261_102);
      for Round in 1 .. 50 loop
         Model := Null_Unbounded_String;
         B.Clear;
         for I in 1 .. 64 loop
            declare
               V : Natural := Alya.Randoms.Draw (G, 32, 16#10FFFF#);
            begin
               while V >= 16#D800# and V <= 16#DFFF# loop
                  V := Alya.Randoms.Draw (G, 32, 16#10FFFF#);
               end loop;
               Append_Scalar (Model, V);
            end;
         end loop;
         B.Insert (To_String (Model));
         Checks.Equal (B.Contents, To_String (Model), "utf8 text round trip");
         Checks.That (Alya.Utf8.Is_Valid (B.Contents),
                      "buffer text valid utf8");
         B.Move_To (B.Length + 1);
         declare
            N : constant Natural := Alya.Randoms.Draw (G, 1, 8);
         begin
            if B.Length >= N then
               B.Delete_Backward (N);
               Delete (Model, Length (Model) - N + 1, Length (Model));
               Checks.Equal (B.Contents, To_String (Model), "utf8 delete sync");
            end if;
         end;
      end loop;
   end Buffer_Utf8_Integration;

   procedure Throughput is
      G : Alya.Randoms.Generator;
      B : Alya.Buffers.Buffer (Capacity => 1_048_576);
      Inserts : constant := 200_000;
      Moves   : constant := 2_000;
      T0, T1  : Ada.Calendar.Time;
   begin
      Checks.Section ("throughput sanity");
      Alya.Randoms.Reset (G, Seed => 7);
      T0 := Ada.Calendar.Clock;
      for I in 1 .. Inserts loop
         B.Insert_Char (Character'Val (Alya.Randoms.Draw (G, 32, 126)));
      end loop;
      for I in 1 .. Moves loop
         B.Move_To (Alya.Randoms.Draw (G, 1, B.Length + 1));
      end loop;
      T1 := Ada.Calendar.Clock;
      Ada.Text_IO.Put_Line
        ("core ops"
         & Natural'Image (Inserts + Moves)
         & " in" & Duration'Image ((T1 - T0) * 1_000.0) & " ms");
      Checks.That (T1 - T0 < 2.0, "core ops inside sanity budget");
   end Throughput;

begin
   Checks.Start ("alya core");
   Initial_State;
   Scripted_Edits;
   Gap_Boundary;
   Property_Model;
   Utf8_Vectors;
   Utf8_Property;
   Buffer_Utf8_Integration;
   Throughput;
   Checks.Finish;
end Alya_Tests;
