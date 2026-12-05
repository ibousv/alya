with Ada.Real_Time;

package Alya.Frames is

   type Counter is limited private;

   procedure Begin_Frame (C : in out Counter);

   procedure End_Frame (C : in out Counter);

   function Last_Ms (C : Counter) return Duration;

   function Fps (C : Counter) return Natural with
     Post => Fps'Result <= 9_999;

   function Frames (C : Counter) return Natural;

   function Overlay_Text (C : Counter) return String with
     Post => Overlay_Text'Result'Length = 14;

private

   History_Len : constant := 60;

   subtype History_Index is Positive range 1 .. History_Len;

   type History_Array is array (History_Index) of Ada.Real_Time.Time_Span;

   type Counter is limited record
      Start_At : Ada.Real_Time.Time := Ada.Real_Time.Clock;
      Last     : Ada.Real_Time.Time_Span := Ada.Real_Time.Time_Span_Zero;
      History  : History_Array := [others => Ada.Real_Time.Time_Span_Zero];
      Filled   : Natural := 0;
      Next_Out : History_Index := 1;
      Total    : Natural := 0;
   end record;

end Alya.Frames;
