package Alya.Utf8 is

   pragma Pure (Alya.Utf8);

   function Is_Valid (S : String) return Boolean;

   function Count (S : String) return Natural with
     Pre => Is_Valid (S);

end Alya.Utf8;
