// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class GroupLayoutType
   {
      
      public static const None:int = 0;
      
      public static const Horizontal:int = 1;
      
      public static const Vertical:int = 2;
      
      public function GroupLayoutType()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "none":
               return None;
            case "hz":
               return Horizontal;
            case "vt":
               return Vertical;
            default:
               return None;
         }
      }
   }
}

