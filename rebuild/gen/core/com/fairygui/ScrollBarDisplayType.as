// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ScrollBarDisplayType
   {
      
      public static const Default:int = 0;
      
      public static const Visible:int = 1;
      
      public static const Auto:int = 2;
      
      public static const Hidden:int = 3;
      
      public function ScrollBarDisplayType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "default":
               return Default;
            case "visible":
               return Visible;
            case "auto":
               return Auto;
            case "hidden":
               return Hidden;
            default:
               return Default;
         }
      }
   }
}

