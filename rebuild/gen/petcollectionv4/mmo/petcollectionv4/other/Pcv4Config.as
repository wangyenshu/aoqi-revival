// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.other
{
   public class Pcv4Config
   {
      
      private static const PATH:String = "petcollectionv4/";
      
      private static const PACKAGE:String = "mmo.petcollectionv4.";
      
      public function Pcv4Config()
      {
         super();
      }
      
      public static function url(param1:String) : String
      {
         return PATH + param1;
      }
      
      public static function cls(param1:String) : String
      {
         return param1;
      }
   }
}

