// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ListSelectionMode
   {
      
      public static const Single:int = 0;
      
      public static const Multiple:int = 1;
      
      public static const Multiple_SingleClick:int = 2;
      
      public static const None:int = 3;
      
      public function ListSelectionMode()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "single":
               return Single;
            case "multiple":
               return Multiple;
            case "multipleSingleClick":
               return Multiple_SingleClick;
            case "none":
               return None;
            default:
               return Single;
         }
      }
   }
}

