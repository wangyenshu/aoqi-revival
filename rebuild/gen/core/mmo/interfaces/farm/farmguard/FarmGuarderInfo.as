// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm.farmguard
{
   public class FarmGuarderInfo
   {
      
      private var _id:int;
      
      private var _time:Number;
      
      private var _pickCount:int;
      
      private var _catchedCount:int;
      
      private var _winCount:int;
      
      private var _failCount:int;
      
      public function FarmGuarderInfo(param1:int, param2:Number = 0, param3:int = 0, param4:int = 0, param5:int = 0, param6:int = 0)
      {
         super();
         this._id = param1;
         this._time = param2;
         this._pickCount = param3;
         this._catchedCount = param4;
         this._winCount = param5;
         this._failCount = param6;
      }
      
      public static function parse(param1:Object) : FarmGuarderInfo
      {
         var _loc2_:FarmGuarderInfo = null;
         var _loc3_:Boolean = Boolean(param1.eg);
         if(_loc3_)
         {
            _loc2_ = new FarmGuarderInfo(param1.gi,param1.ed,param1.p,param1.c,param1.w,param1.f);
         }
         else
         {
            _loc2_ = new FarmGuarderInfo(-1);
         }
         return _loc2_;
      }
      
      public function reset() : void
      {
         this._id = -1;
         this._time = 0;
         this._pickCount = 0;
         this._catchedCount = 0;
         this._winCount = 0;
         this._failCount = 0;
      }
      
      public function hire(param1:int, param2:Number) : void
      {
         this.reset();
         this._id = param1;
         this._time = param2;
      }
      
      public function get teamId() : int
      {
         return this._id;
      }
      
      public function get restTime() : Number
      {
         return this._time;
      }
      
      public function get pickCount() : int
      {
         return this._pickCount;
      }
      
      public function get catchedCount() : int
      {
         return this._catchedCount;
      }
      
      public function get winCount() : int
      {
         return this._winCount;
      }
      
      public function get failCount() : int
      {
         return this._failCount;
      }
      
      public function clone() : FarmGuarderInfo
      {
         return new FarmGuarderInfo(this._id,this._time,this._pickCount,this._catchedCount,this._winCount,this._failCount);
      }
   }
}

