// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import flash.text.TextFormatAlign;
   
   public class AlignType
   {
      
      public static const Left:int = 0;
      
      public static const Center:int = 1;
      
      public static const Right:int = 2;
      
      public function AlignType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "left":
               return Left;
            case "center":
               return Center;
            case "right":
               return Right;
            default:
               return Left;
         }
      }
      
      public static function toString(param1:int) : String
      {
         return param1 == Left ? TextFormatAlign.LEFT : (param1 == Center ? TextFormatAlign.CENTER : TextFormatAlign.RIGHT);
      }
   }
}

