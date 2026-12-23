// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.config
{
   public class GammaConfig
   {
      
      private static const PRE_URL:String = "map/";
      
      private static const PRE_CLS:String = "mmo.map.gamma.";
      
      public function GammaConfig()
      {
         super();
      }
      
      public static function url(param1:String) : String
      {
         return PRE_URL + param1;
      }
      
      public static function cls(param1:String) : String
      {
         return PRE_CLS + param1;
      }
   }
}

