// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pethatch
{
   public class HatchEggInfo
   {
      
      private var _nSlotId:int;
      
      private var _nEggId:int;
      
      private var _nFinishTime:Number;
      
      private var _nSavingTime:int;
      
      public function HatchEggInfo()
      {
         super();
      }
      
      public static function parse(param1:Object) : HatchEggInfo
      {
         var _loc2_:HatchEggInfo = new HatchEggInfo();
         _loc2_._nSlotId = int(param1.hi);
         _loc2_._nEggId = int(param1.pi);
         _loc2_._nFinishTime = Number(param1.hot);
         _loc2_._nSavingTime = int(param1.st);
         return _loc2_;
      }
      
      public function get slotId() : int
      {
         return this._nSlotId;
      }
      
      public function get eggId() : int
      {
         return this._nEggId;
      }
      
      public function set finishTime(param1:Number) : void
      {
         this._nFinishTime = param1;
      }
      
      public function get finishTime() : Number
      {
         return this._nFinishTime;
      }
      
      public function get savingTime() : int
      {
         return this._nSavingTime;
      }
   }
}

