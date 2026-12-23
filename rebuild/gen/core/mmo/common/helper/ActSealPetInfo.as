// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   public class ActSealPetInfo
   {
      
      private var _raceId:int;
      
      private var _sealTimes:int;
      
      public function ActSealPetInfo(param1:int, param2:int)
      {
         super();
         this._raceId = param1;
         this._sealTimes = param2;
      }
      
      public static function parseInfo(param1:String) : ActSealPetInfo
      {
         var _loc2_:Array = param1.split(":");
         if(_loc2_.length > 1)
         {
            return new ActSealPetInfo(parseInt(_loc2_[0]),parseInt(_loc2_[1]));
         }
         return new ActSealPetInfo(parseInt(_loc2_[0]),1);
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get sealTimes() : int
      {
         return this._sealTimes;
      }
   }
}

