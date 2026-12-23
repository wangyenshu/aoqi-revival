// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.compatible
{
   public class H5
   {
      
      public static const yes:Boolean = false;
      
      public static const no:Boolean = !yes;
      
      public function H5()
      {
         super();
      }
      
      public static function s(param1:*, param2:*) : *
      {
         return yes ? param1 : param2;
      }
      
      public static function select(param1:*, param2:*) : *
      {
         return yes ? param1 : param2;
      }
      
      public static function call(param1:Function, param2:Function) : *
      {
         return (yes ? param1 : param2).call();
      }
   }
}

