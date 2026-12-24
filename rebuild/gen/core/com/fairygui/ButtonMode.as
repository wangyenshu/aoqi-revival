// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ButtonMode
   {
      
      public static const Common:int = 0;
      
      public static const Check:int = 1;
      
      public static const Radio:int = 2;
      
      public function ButtonMode()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "Common":
               return Common;
            case "Check":
               return Check;
            case "Radio":
               return Radio;
            default:
               return Common;
         }
      }
   }
}

