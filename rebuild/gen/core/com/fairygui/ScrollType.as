// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ScrollType
   {
      
      public static const Horizontal:int = 0;
      
      public static const Vertical:int = 1;
      
      public static const Both:int = 2;
      
      public function ScrollType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "horizontal":
               return Horizontal;
            case "vertical":
               return Vertical;
            case "both":
               return Both;
            default:
               return Vertical;
         }
      }
   }
}

