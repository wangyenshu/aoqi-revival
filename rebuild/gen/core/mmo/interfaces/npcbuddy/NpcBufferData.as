// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npcbuddy
{
   public class NpcBufferData
   {
      
      private var _npcId:int;
      
      private var _bufferName:String;
      
      private var _desc:String;
      
      private var _totalTimes:int;
      
      private var _materialCountId:int;
      
      public function NpcBufferData(param1:int, param2:String, param3:String, param4:int, param5:int)
      {
         super();
         this._npcId = param1;
         this._bufferName = param2;
         this._desc = param3;
         this._totalTimes = param4;
         this._materialCountId = param5;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get bufferName() : String
      {
         return this._bufferName;
      }
      
      public function get npcId() : int
      {
         return this._npcId;
      }
      
      public function get materialCountId() : int
      {
         return this._materialCountId;
      }
      
      public function get totalTimes() : int
      {
         return this._totalTimes;
      }
   }
}

