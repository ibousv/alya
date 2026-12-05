package Alya.Checks is

   procedure Start (Suite_Name : String);

   procedure Section (Name : String);

   procedure That (Condition : Boolean; Label : String);

   procedure Equal (Actual : String; Expected : String; Label : String);

   procedure Equal (Actual : Character; Expected : Character; Label : String);

   procedure Equal (Actual : Natural; Expected : Natural; Label : String);

   procedure Finish;

end Alya.Checks;
