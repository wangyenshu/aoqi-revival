// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   public class BudDomainGrowingPetDefine
   {
      
      private var _raceId:int = 0;
      
      private var _displayRaceId:int = 0;
      
      private var _name:String;
      
      private var _isOnline:int = 0;
      
      private var _minDomainLv:int = 0;
      
      private var _growLevelMins:Array = [];
      
      private var _totalMins:Number = 0;
      
      private var _qualityRate:String;
      
      private var _interactDecTime:int = 0;
      
      private var _desc:String = "";
      
      private var _hotPet:int = 0;
      
      private var _sceneName:String = "";
      
      private var _dictionaryId:int = 0;
      
      public function BudDomainGrowingPetDefine(param1:int, param2:int, param3:String, param4:int, param5:int, param6:Number, param7:String, param8:int, param9:String, param10:int, param11:String, param12:int)
      {
         super();
         this._raceId = param1;
         this._displayRaceId = param2;
         this._name = param3;
         this._isOnline = param4;
         this._minDomainLv = param5;
         this._totalMins = param6;
         var _loc13_:Number = Math.floor(param6 / 3);
         this._growLevelMins = [_loc13_,param6 - _loc13_];
         this._qualityRate = param7;
         this._interactDecTime = param8;
         this._desc = param9;
         this._hotPet = param10;
         this._sceneName = param11;
         this._dictionaryId = param12;
      }
      
      public function get growLevelMins() : Array
      {
         return this._growLevelMins;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get displayRaceId() : int
      {
         return this._displayRaceId;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get isOnline() : Boolean
      {
         return this._isOnline > 0;
      }
      
      public function get minDomainLv() : int
      {
         return this._minDomainLv;
      }
      
      public function get totalMins() : Number
      {
         return this._totalMins;
      }
      
      public function get qualityRate() : String
      {
         return this._qualityRate;
      }
      
      public function get qualityRates() : Array
      {
         return this._qualityRate.split("#");
      }
      
      public function get interactDecTime() : int
      {
         return this._interactDecTime;
      }
      
      public function get desc_html() : String
      {
         return this._desc;
      }
      
      public function get isHotPet() : Boolean
      {
         return this._hotPet == 1;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function get dictionaryId() : int
      {
         return this._dictionaryId;
      }
   }
}

