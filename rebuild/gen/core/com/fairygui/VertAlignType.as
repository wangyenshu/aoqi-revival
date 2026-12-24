// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class VertAlignType
   {
      
      public static const Top:int = 0;
      
      public static const Middle:int = 1;
      
      public static const Bottom:int = 2;
      
      public function VertAlignType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "top":
               return Top;
            case "middle":
               return Middle;
            case "bottom":
               return Bottom;
            default:
               return Top;
         }
      }
   }
}

