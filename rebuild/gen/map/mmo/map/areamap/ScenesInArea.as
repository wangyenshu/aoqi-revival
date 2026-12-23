// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.areamap
{
   public class ScenesInArea
   {
      
      public var _areaName:String;
      
      public var _sceneNames:Array;
      
      public var _desc:String;
      
      private var _arrayNeedAddSceneData:Array;
      
      public function ScenesInArea(param1:String, param2:String, param3:Array, param4:Array)
      {
         super();
         this._desc = param2;
         this._areaName = param1;
         this._sceneNames = param3;
         this._arrayNeedAddSceneData = param4;
      }
      
      public function get arrayNeedAddSceneData() : Array
      {
         return this._arrayNeedAddSceneData;
      }
   }
}

