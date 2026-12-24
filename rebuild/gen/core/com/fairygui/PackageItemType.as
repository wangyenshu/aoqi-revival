// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class PackageItemType
   {
      
      public static const Image:int = 0;
      
      public static const Swf:int = 1;
      
      public static const MovieClip:int = 2;
      
      public static const Sound:int = 3;
      
      public static const Component:int = 4;
      
      public static const Misc:int = 5;
      
      public static const Font:int = 6;
      
      public function PackageItemType()
      {
         super();
      }
      
      public static function parseType(param1:String) : int
      {
         switch(param1)
         {
            case "image":
               return Image;
            case "movieclip":
               return MovieClip;
            case "sound":
               return Sound;
            case "component":
               return Component;
            case "swf":
               return Swf;
            case "font":
               return Font;
            default:
               return Misc;
         }
      }
   }
}

