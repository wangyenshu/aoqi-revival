// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class AutoSizeType
   {
      
      public static const None:int = 0;
      
      public static const Both:int = 1;
      
      public static const Height:int = 2;
      
      public static const Shrink:int = 3;
      
      public function AutoSizeType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "none":
               return None;
            case "both":
               return Both;
            case "height":
               return Height;
            case "shrink":
               return Shrink;
            default:
               return None;
         }
      }
   }
}

