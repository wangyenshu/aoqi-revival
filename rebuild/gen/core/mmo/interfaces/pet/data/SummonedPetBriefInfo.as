// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.formation.FormationPetInfo;
   
   public class SummonedPetBriefInfo
   {
      
      private var _id:int;
      
      private var _raceId:int;
      
      private var _faceId:int;
      
      private var _level:int;
      
      private var _battlePower:int;
      
      public function SummonedPetBriefInfo()
      {
         super();
      }
      
      public static function parse(param1:Object) : SummonedPetBriefInfo
      {
         if(param1 is SummonedPetBriefInfo)
         {
            return param1 as SummonedPetBriefInfo;
         }
         var _loc2_:SummonedPetBriefInfo = new SummonedPetBriefInfo();
         _loc2_._id = param1.id;
         _loc2_._raceId = param1.r;
         _loc2_._faceId = param1.fr;
         _loc2_._level = param1.lv;
         _loc2_._battlePower = param1.zdl;
         return _loc2_;
      }
      
      public static function createByFormationPetInfo(param1:FormationPetInfo) : SummonedPetBriefInfo
      {
         var _loc2_:SummonedPetBriefInfo = new SummonedPetBriefInfo();
         _loc2_._id = param1.id;
         _loc2_._raceId = param1.raceId;
         _loc2_._faceId = param1.faceId;
         _loc2_._level = param1.level;
         _loc2_._battlePower = param1.battlePower;
         return _loc2_;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get faceId() : int
      {
         return this._faceId;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get battlePower() : int
      {
         return this._battlePower;
      }
   }
}

