// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   public class ClothUseInfo
   {
      
      private var _clothId:int;
      
      private var _totalTimes:int;
      
      private var _useCount:int;
      
      private var _lastUseTime:Number;
      
      public function ClothUseInfo(param1:int)
      {
         super();
         this._clothId = param1;
         this._useCount = 0;
         this._totalTimes = 0;
         this._lastUseTime = new Date().getTime();
      }
      
      public function get clothId() : int
      {
         return this._clothId;
      }
      
      public function get useCount() : int
      {
         return this._useCount;
      }
      
      public function get haveUsed() : Boolean
      {
         if(this._useCount > 0)
         {
            return true;
         }
         return false;
      }
      
      public function get totalTimes() : int
      {
         return this._totalTimes;
      }
      
      public function get lastUseTime() : Number
      {
         return this._lastUseTime;
      }
      
      public function addUseTime() : void
      {
         ++this._totalTimes;
         ++this._useCount;
         this._lastUseTime = new Date().getTime();
      }
      
      public function unUse() : void
      {
         --this._useCount;
         if(this._useCount < 0)
         {
            this._useCount = 0;
            throw new Error("useCount < 0");
         }
      }
   }
}

