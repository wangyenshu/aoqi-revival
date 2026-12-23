// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.prettyimpress.word
{
   import flash.utils.ByteArray;
   import mmo.common.Text;
   
   public class WordsHelper
   {
      
      private static const COLOR_LABEL:String = "<font color=\'#Color_Value_Pattern\'>Content_Pattern</font>";
      
      public static const BLACK:uint = 0;
      
      public static const WHITE:uint = 16777215;
      
      public static const RED:uint = 16711680;
      
      public static const GREEN:uint = 65280;
      
      public static const BLUE:uint = 255;
      
      public static const YELLOW:uint = 16776960;
      
      public static const LIGHT_BLUE:uint = 65535;
      
      public static const PURPLE:uint = 16711935;
      
      public static const ORANGE:uint = 16750848;
      
      public function WordsHelper()
      {
         super();
      }
      
      public static function getSplitByWordArray(param1:String) : Array
      {
         param1 = Text.SBCtoDBC(param1);
         var _loc2_:RegExp = /[一-龥]|\s|[a-zA-Z]+|[0-9]+|[!-〞]|[︰-￥]/g;
         return param1.match(_loc2_);
      }
      
      public static function setThisStrColor(param1:String, param2:uint, param3:Boolean = true) : String
      {
         var _loc4_:RegExp = /Color_Value_Pattern/g;
         var _loc5_:RegExp = /Content_Pattern/g;
         var _loc6_:String = COLOR_LABEL.concat();
         _loc6_ = _loc6_.replace(_loc4_,param2.toString(16));
         return _loc6_.replace(_loc5_,param1);
      }
      
      public static function getStringByteLength(param1:String) : Number
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeMultiByte(param1,"gb2312");
         return _loc2_.length;
      }
   }
}

