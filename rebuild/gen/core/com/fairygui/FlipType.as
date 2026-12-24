// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class FlipType
   {
      
      public static const None:int = 0;
      
      public static const Horizontal:int = 1;
      
      public static const Vertical:int = 2;
      
      public static const Both:int = 3;
      
      public function FlipType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "hz":
               return FlipType.Horizontal;
            case "vt":
               return FlipType.Vertical;
            case "both":
               return FlipType.Both;
            default:
               return FlipType.None;
         }
      }
   }
}

