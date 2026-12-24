// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class ChildrenRenderOrder
   {
      
      public static const Ascent:int = 0;
      
      public static const Descent:int = 1;
      
      public static const Arch:int = 2;
      
      public function ChildrenRenderOrder()
      {
         super();
      }
      
      public static function parse(param1:String) : int
      {
         switch(param1)
         {
            case "ascent":
               return Ascent;
            case "descent":
               return Descent;
            case "arch":
               return Arch;
            default:
               return Ascent;
         }
      }
   }
}

