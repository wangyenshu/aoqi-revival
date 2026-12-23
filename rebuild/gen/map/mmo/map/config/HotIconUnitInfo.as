// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   import com.adobe.utils.StringUtil;
   
   public class HotIconUnitInfo
   {
      
      private var _key:String;
      
      private var _handler:String;
      
      private var _tipContent:String;
      
      private var _appearCondition:String;
      
      private var _showPetIconRaceId:int;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _mapFrame:int;
      
      private var _container:String;
      
      public function HotIconUnitInfo(param1:String, param2:String, param3:String, param4:String, param5:int, param6:Number, param7:Number, param8:String)
      {
         super();
         this._key = param1;
         this._handler = param2;
         this._tipContent = param3;
         this._appearCondition = param4;
         this._showPetIconRaceId = param5;
         this._x = param6;
         this._y = param7;
         this._container = param8;
         this._mapFrame = 1;
      }
      
      public function setMapFrame(param1:int) : void
      {
         this._mapFrame = param1;
      }
      
      public function get container() : String
      {
         if(StringUtil.isNullOrEmpty(this._container))
         {
            return "area";
         }
         return this._container;
      }
      
      public function get key() : String
      {
         return this._key;
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function get showPetIconRaceId() : int
      {
         return this._showPetIconRaceId;
      }
      
      public function get appearCondition() : String
      {
         return this._appearCondition;
      }
      
      public function get tipContent() : String
      {
         return this._tipContent;
      }
      
      public function get handler() : String
      {
         return this._handler;
      }
      
      public function get mapFrame() : int
      {
         return this._mapFrame;
      }
   }
}

