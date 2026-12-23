// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   public class TipsTittleInfo
   {
      
      private var _name:String;
      
      private var _iconType:String;
      
      private var _txtUnitInfoVec:Vector.<TipsTxtUnitInfo>;
      
      public function TipsTittleInfo(param1:String, param2:String, param3:Vector.<TipsTxtUnitInfo>)
      {
         super();
         this._name = param1;
         this._iconType = param2;
         this._txtUnitInfoVec = param3;
      }
      
      public function get txtUnitInfoVec() : Vector.<TipsTxtUnitInfo>
      {
         return this._txtUnitInfoVec;
      }
      
      public function get iconType() : String
      {
         return this._iconType;
      }
      
      public function get name() : String
      {
         return this._name;
      }
   }
}

