// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import flash.text.Font;
   import flash.text.FontStyle;
   import flash.text.TextFormat;
   
   public class FontUtils
   {
      
      private static var sEmbeddedFonts:Array = null;
      
      public function FontUtils()
      {
         super();
      }
      
      public static function updateEmbeddedFonts() : void
      {
         sEmbeddedFonts = null;
      }
      
      public static function isEmbeddedFont(param1:TextFormat) : Boolean
      {
         var _loc2_:Font = null;
         var _loc3_:String = null;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         if(sEmbeddedFonts == null)
         {
            sEmbeddedFonts = Font.enumerateFonts(false);
         }
         for each(_loc2_ in sEmbeddedFonts)
         {
            _loc3_ = _loc2_.fontStyle;
            _loc4_ = _loc3_ == FontStyle.BOLD || _loc3_ == FontStyle.BOLD_ITALIC;
            _loc5_ = _loc3_ == FontStyle.ITALIC || _loc3_ == FontStyle.BOLD_ITALIC;
            _loc6_ = param1.bold == null ? false : Boolean(param1.bold);
            _loc7_ = param1.italic == null ? false : Boolean(param1.italic);
            if(param1.font == _loc2_.fontName && _loc7_ == _loc5_ && _loc6_ == _loc4_)
            {
               return true;
            }
         }
         return false;
      }
   }
}

