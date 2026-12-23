// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.autochess
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class ACPetData
   {
      
      private static const DEFAULT_MAX_POWER:int = 100;
      
      private var _raceId:int;
      
      private var _name:String;
      
      private var _star:int;
      
      private var _prop:int;
      
      private var _job:int;
      
      private var _sex:int;
      
      private var _quality:int;
      
      private var _ad:int;
      
      private var _ap:int;
      
      private var _adDefense:int;
      
      private var _apDefense:int;
      
      private var _hp:int;
      
      private var _speed:int;
      
      private var _faceId:int;
      
      private var _tag:String;
      
      private var _normalSkill:int;
      
      private var _specialSkill:int;
      
      private var _superSkill:int;
      
      private var _collectionDesc:String;
      
      private var _partner:int;
      
      private var _item:PetDictionaryDataItem;
      
      public function ACPetData(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int, param10:int, param11:int, param12:int, param13:int, param14:int, param15:String, param16:int, param17:int, param18:int, param19:String, param20:int)
      {
         super();
         this._raceId = param1;
         this._name = param2;
         this._star = param3;
         this._prop = param4;
         this._job = param5;
         this._sex = param6;
         this._quality = param7;
         this._ad = param8;
         this._ap = param9;
         this._adDefense = param10;
         this._apDefense = param11;
         this._hp = param12;
         this._speed = param13;
         this._faceId = param14;
         this._tag = param15;
         this._normalSkill = param16;
         this._specialSkill = param17;
         this._superSkill = param18;
         this._collectionDesc = param19;
         this._partner = param20;
         this._item = PetDictionaryDataItem.createAC(this._raceId,this._name,this._prop + "",this._job + "",this._normalSkill,this._specialSkill,this._superSkill,120,this._sex);
      }
      
      public function get petDataItem() : PetDictionaryDataItem
      {
         return this._item;
      }
      
      public function get maxPower() : int
      {
         var _loc1_:int = DEFAULT_MAX_POWER;
         if(this._superSkill > 0)
         {
            _loc1_ = 150;
         }
         return _loc1_;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get star() : int
      {
         return this._star;
      }
      
      public function get prop() : int
      {
         return this._prop;
      }
      
      public function get job() : int
      {
         return this._job;
      }
      
      public function get sex() : int
      {
         return this._sex;
      }
      
      public function get quality() : int
      {
         return this._quality;
      }
      
      public function get ad() : int
      {
         return this._ad;
      }
      
      public function get ap() : int
      {
         return this._ap;
      }
      
      public function get adDefense() : int
      {
         return this._adDefense;
      }
      
      public function get apDefense() : int
      {
         return this._apDefense;
      }
      
      public function get hp() : int
      {
         return this._hp;
      }
      
      public function get speed() : int
      {
         return this._speed;
      }
      
      public function get faceId() : int
      {
         return this._faceId;
      }
      
      public function get tag() : String
      {
         return this._tag;
      }
      
      public function get normalSkill() : int
      {
         return this._normalSkill;
      }
      
      public function get specialSkill() : int
      {
         return this._specialSkill;
      }
      
      public function get superSkill() : int
      {
         return this._superSkill;
      }
      
      public function get collectionDesc() : String
      {
         return this._collectionDesc;
      }
      
      public function get partner() : int
      {
         return this._partner;
      }
   }
}

