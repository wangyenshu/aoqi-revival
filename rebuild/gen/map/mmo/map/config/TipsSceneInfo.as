// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.config
{
   public class TipsSceneInfo
   {
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _tittleVec:Vector.<TipsTittleInfo>;
      
      public function TipsSceneInfo(param1:String, param2:String, param3:Vector.<TipsTittleInfo>)
      {
         super();
         this._name = param1;
         this._desc = param2;
         this._tittleVec = param3;
      }
      
      public function get tittleVec() : Vector.<TipsTittleInfo>
      {
         return this._tittleVec;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get name() : String
      {
         return this._name;
      }
   }
}

