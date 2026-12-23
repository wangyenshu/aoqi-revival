// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.text.StyleSheet;
   
   public class CustomStyleSheet
   {
      
      public function CustomStyleSheet()
      {
         super();
      }
      
      public static function getDefaultLinkStyle() : StyleSheet
      {
         var _loc1_:StyleSheet = new StyleSheet();
         _loc1_.parseCSS("a{ font-family:\'宋体\'; font-size:12px;}" + " a:link, a:visited {\tcolor:#0066CC;\ttext-decoration:none} a:hover {\tcolor:#0066CC;\ttext-decoration:underline} a:active{text-decoration:underline}");
         return _loc1_;
      }
      
      public static function getShortLinkStyle(param1:int) : StyleSheet
      {
         var _loc2_:StyleSheet = new StyleSheet();
         _loc2_.parseCSS("a{ font-family:\'宋体\'; font-size:12px; display: block; width: " + param1 + "px; overflow: hidden; white-space: nowrap; -o-text-overflow: ellipsis; text-overflow: ellipsis;}" + " a:link, a:visited {\tcolor:#0066CC;\ttext-decoration:none} a:hover {\tcolor:#0066CC;\ttext-decoration:underline} a:active{text-decoration:underline}");
         return _loc2_;
      }
   }
}

