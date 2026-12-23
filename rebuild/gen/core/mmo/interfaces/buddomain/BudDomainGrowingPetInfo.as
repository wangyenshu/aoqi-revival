// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   public class BudDomainGrowingPetInfo
   {
      
      private var _domainId:int = 0;
      
      private var _raceId:int = 0;
      
      private var _displayRaceId:int = 0;
      
      private var _genderId:int = 0;
      
      private var _harvestPetId:int = 0;
      
      private var _endGrowTime:Number = 0;
      
      private var _qualityRates:Array = [];
      
      private var _multiOutputTypes:Array = [];
      
      private var _multiOutputs:Array = [];
      
      private var _extraOutputTypes:Array = [];
      
      private var _extraOutputs:Array = [];
      
      private var _multiScore:Number = 0;
      
      private var _extraScore:int = 0;
      
      private var _define:BudDomainGrowingPetDefine;
      
      private var _takePhotoCount:int = 0;
      
      public function BudDomainGrowingPetInfo()
      {
         super();
      }
      
      public function get define() : BudDomainGrowingPetDefine
      {
         return this._define;
      }
      
      public function set define(param1:BudDomainGrowingPetDefine) : void
      {
         this._define = param1;
      }
      
      public function parseServerObject(param1:*) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         if(this._harvestPetId > 0)
         {
            return;
         }
         this._domainId = param1["di"];
         this._raceId = param1["ri"];
         this._displayRaceId = param1["dri"];
         this._genderId = param1["gi"];
         this._harvestPetId = param1["hpi"];
         this._endGrowTime = param1["egt"];
         this._qualityRates = param1["qr"].split("#");
         this._multiScore = param1["ms"];
         this._extraScore = param1["es"];
         if(param1["mo"] != null && param1["mo"] != "")
         {
            for each(_loc2_ in param1["mo"].split("#"))
            {
               _loc3_ = _loc2_.split("-");
               this._multiOutputTypes.push(_loc3_[0]);
               this._multiOutputs.push(_loc3_[1]);
            }
         }
         if(param1["eo"] != null && param1["eo"] != "")
         {
            for each(_loc4_ in param1["eo"].split("#"))
            {
               _loc5_ = _loc4_.split("-");
               this._extraOutputTypes.push(_loc5_[0]);
               this._extraOutputs.push(_loc5_[1]);
            }
         }
      }
      
      public function get domainId() : int
      {
         return this._domainId;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get displayRaceId() : int
      {
         return this._displayRaceId;
      }
      
      public function get genderId() : int
      {
         return this._genderId;
      }
      
      public function get endGrowTime() : Number
      {
         return this._endGrowTime;
      }
      
      public function get qualityRates() : Array
      {
         return this._qualityRates;
      }
      
      public function get multiOutputTypes() : Array
      {
         return this._multiOutputTypes;
      }
      
      public function get multiOutputs() : Array
      {
         return this._multiOutputs;
      }
      
      public function get extraOutputTypes() : Array
      {
         return this._extraOutputTypes;
      }
      
      public function get extraOutputs() : Array
      {
         return this._extraOutputs;
      }
      
      public function get multiScore() : Number
      {
         return this._multiScore;
      }
      
      public function get extraScore() : int
      {
         return this._extraScore;
      }
      
      public function get takePhotoCount() : int
      {
         return this._takePhotoCount;
      }
      
      public function set takePhotoCount(param1:int) : void
      {
         this._takePhotoCount = param1;
      }
      
      public function get harvestPetId() : int
      {
         return this._harvestPetId;
      }
   }
}

