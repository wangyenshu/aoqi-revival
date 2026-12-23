// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npc
{
   public class NpcGenerateInfo
   {
      
      private var _id:int;
      
      private var _viewId:int;
      
      private var _x:int;
      
      private var _y:int;
      
      private var _type:String;
      
      public function NpcGenerateInfo(param1:int, param2:int, param3:int, param4:int, param5:String)
      {
         super();
         this._id = param1;
         this._viewId = param2;
         this._x = param3;
         this._y = param4;
         this._type = param5;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get viewId() : int
      {
         return this._viewId;
      }
      
      public function get x() : int
      {
         return this._x;
      }
      
      public function get y() : int
      {
         return this._y;
      }
      
      public function get type() : String
      {
         return this._type;
      }
      
      public function toString() : String
      {
         return "id:" + this._id + " viewId:" + this._viewId + " x:" + this._x + " y:" + this._y + " type:" + this._type;
      }
   }
}

