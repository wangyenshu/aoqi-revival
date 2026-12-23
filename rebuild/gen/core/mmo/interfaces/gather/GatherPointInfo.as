// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gather
{
   public class GatherPointInfo
   {
      
      private var _gatherPointId:int = 0;
      
      private var _materialId:int = 0;
      
      private var _sceneName:String = "";
      
      private var _x:Number = 0;
      
      private var _y:Number = 0;
      
      private var _clsName:String = "";
      
      private var _resUrl:String = "";
      
      private var _remaining:int = 0;
      
      private var _sceneLayer:String = "";
      
      private var _extData:Object;
      
      public function GatherPointInfo(param1:int, param2:int, param3:String, param4:Number, param5:Number, param6:String, param7:String, param8:String = "backGround")
      {
         super();
         this._gatherPointId = param1;
         this._materialId = param2;
         this._sceneName = param3;
         this._x = param4;
         this._y = param5;
         this._clsName = param6;
         this._resUrl = param7;
         this._sceneLayer = param8;
      }
      
      public function get gatherPointId() : int
      {
         return this._gatherPointId;
      }
      
      public function get materialId() : int
      {
         return this._materialId;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function get clsName() : String
      {
         return this._clsName;
      }
      
      public function get resUrl() : String
      {
         return this._resUrl;
      }
      
      public function get remaining() : int
      {
         return this._remaining;
      }
      
      public function set remaining(param1:int) : void
      {
         this._remaining = param1;
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
      
      public function get sceneLayer() : String
      {
         return this._sceneLayer;
      }
   }
}

