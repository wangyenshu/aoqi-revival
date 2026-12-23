// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   import flash.display.MovieClip;
   
   public class HotIconItem
   {
      
      private var _mcIcon:MovieClip;
      
      private var _info:HotIconUnitInfo;
      
      public function HotIconItem(param1:MovieClip, param2:HotIconUnitInfo)
      {
         super();
         this._mcIcon = param1;
         this._info = param2;
      }
      
      public function get mcIcon() : MovieClip
      {
         return this._mcIcon;
      }
      
      public function get info() : HotIconUnitInfo
      {
         return this._info;
      }
   }
}

