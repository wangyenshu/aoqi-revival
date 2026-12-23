// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetDataItem
   {
      
      private var _raceId:int;
      
      private var _yuanSouMaxZhanDouLi:int;
      
      private var _basicZhanDouLi:int;
      
      private var _basicExp:int;
      
      private var _expType:int;
      
      private var _growthValue:Number;
      
      private var _rankSub:int;
      
      private var _baseStatus:PetDataBaseStats;
      
      public function PetDataItem()
      {
         super();
      }
      
      public static function create(param1:XML) : PetDataItem
      {
         var _loc2_:PetDataItem = new PetDataItem();
         _loc2_.parse(param1);
         return _loc2_;
      }
      
      public function parse(param1:XML) : void
      {
         this._raceId = int(param1.@RaceId);
         this._basicZhanDouLi = int(param1.@BasicZhanDouLi);
         this._basicExp = int(param1.@BasicExp);
         this._expType = int(param1.@ExpType);
         this._growthValue = Number(param1.@growthValue);
         if(this._growthValue == 0)
         {
            this._growthValue = 1;
         }
         this._yuanSouMaxZhanDouLi = int(param1.@YuanSou);
         this._rankSub = int(param1.@rankSub);
         this._baseStatus = PetDataBaseStats.create(param1.@BaseStatuses);
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get basicZhanDouLi() : int
      {
         return this._basicZhanDouLi;
      }
      
      public function get basicExp() : int
      {
         return this._basicExp;
      }
      
      public function get expType() : int
      {
         return this._expType;
      }
      
      public function get growthValue() : Number
      {
         return this._growthValue;
      }
      
      public function get yuanSouMaxZhanDouLi() : int
      {
         return this._yuanSouMaxZhanDouLi;
      }
      
      public function get rankSub() : int
      {
         return this._rankSub;
      }
      
      public function get baseStatus() : PetDataBaseStats
      {
         return this._baseStatus;
      }
   }
}

