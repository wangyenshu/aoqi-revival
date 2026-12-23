// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luoshagaintest
{
   public class LuoShaGainInfo
   {
      
      private var _hasDone:Boolean;
      
      private var _unlockSandSeal:Boolean;
      
      private var _arrBeatLuoSaIds:Array;
      
      private var _arrCallCoagentIds:Array;
      
      public function LuoShaGainInfo()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : LuoShaGainInfo
      {
         var _loc2_:LuoShaGainInfo = new LuoShaGainInfo();
         _loc2_._hasDone = Boolean(param1.h);
         _loc2_._unlockSandSeal = Boolean(param1[1]);
         _loc2_._arrBeatLuoSaIds = [];
         _loc2_._arrBeatLuoSaIds.push(Boolean(param1[2]));
         _loc2_._arrBeatLuoSaIds.push(Boolean(param1[4]));
         _loc2_._arrBeatLuoSaIds.push(Boolean(param1[6]));
         _loc2_._arrCallCoagentIds = [];
         _loc2_._arrCallCoagentIds.push(Boolean(param1[3]));
         _loc2_._arrCallCoagentIds.push(Boolean(param1[5]));
         _loc2_._arrCallCoagentIds.push(Boolean(param1[7]));
         return _loc2_;
      }
      
      public function get hasDone() : Boolean
      {
         return this._hasDone;
      }
      
      public function setHasDone() : void
      {
         this._hasDone = true;
      }
      
      public function get unlockSandSealVaule() : Boolean
      {
         return this._unlockSandSeal;
      }
      
      public function unlockSeal_KuangSha() : void
      {
         this._unlockSandSeal = true;
      }
      
      public function get arrBeatLuoSaIds() : Array
      {
         return this._arrBeatLuoSaIds;
      }
      
      public function setBeatLuoSaIds(param1:int) : void
      {
         this._arrBeatLuoSaIds[param1 - 1] = true;
      }
      
      public function get arrCallCoagentIds() : Array
      {
         return this._arrCallCoagentIds;
      }
      
      public function setCallCoagentId(param1:int) : void
      {
         this._arrCallCoagentIds[param1 - 1] = true;
      }
   }
}

