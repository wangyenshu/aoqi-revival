// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.plantseed.PlantSeed;
   
   public class UserPlant extends UserMaterial
   {
      
      private var _userPlantId:int;
      
      private var _landId:int;
      
      private var _curSeason:int;
      
      private var _curOutput:int;
      
      private var _curState:int;
      
      private var _growTime:int;
      
      private var _pick:int;
      
      private var _growPhase:int;
      
      private var _hasPest:Boolean;
      
      private var _hasWeed:Boolean;
      
      private var _mulExp:Number;
      
      private var _mulOutput:Number;
      
      private var _magicOutput:Number;
      
      public function UserPlant(param1:Material)
      {
         super(param1,MaterialTypes.PLANT,1,1);
      }
      
      public static function parse(param1:Object) : UserPlant
      {
         var _loc2_:int = int(param1.r);
         var _loc3_:IPlantService = ServiceContainer.getService(IPlantService);
         var _loc4_:Material = _loc3_.getMaterialById(_loc2_);
         var _loc5_:UserPlant = new UserPlant(_loc4_);
         _loc5_.parseData(param1);
         return _loc5_;
      }
      
      public function parseData(param1:Object) : void
      {
         this._userPlantId = param1.ci;
         this._landId = param1.hi;
         this._curSeason = param1.s;
         this._curOutput = param1.fc;
         this._curState = param1.rm;
         this._growTime = param1.gt / 1000 / 60;
         this._pick = param1.p;
         this._growPhase = param1.gp;
         this._hasPest = param1.pest;
         this._hasWeed = param1.weed;
         this._mulExp = param1.me;
         this._mulOutput = param1.mo;
         this._magicOutput = param1.mmo;
      }
      
      public function get userPlantId() : int
      {
         return this._userPlantId;
      }
      
      public function get plantId() : int
      {
         return this.materialId;
      }
      
      public function get landId() : int
      {
         return this._landId;
      }
      
      public function get currentSeason() : int
      {
         return this._curSeason;
      }
      
      public function get currentOutput() : int
      {
         return this._curOutput;
      }
      
      public function get currentState() : int
      {
         return this._curState;
      }
      
      public function get growTime() : int
      {
         return this._growTime;
      }
      
      public function get needDayDesc() : String
      {
         var _loc1_:int = Plant(this.material).needTime - this._growTime;
         return PlantSeed.min2DHM(_loc1_);
      }
      
      public function get growRate() : int
      {
         return this._growTime / Plant(this.material).needTime * 100;
      }
      
      public function get growPhase() : int
      {
         return this._growPhase;
      }
      
      public function get growPhaseDesc() : String
      {
         var _loc1_:int = this._growPhase;
         return PlantGrowPhase.GROW_DESC[_loc1_];
      }
      
      public function get pickState() : int
      {
         return this._pick;
      }
      
      public function get hasPest() : Boolean
      {
         return this._hasPest;
      }
      
      public function removePest() : void
      {
         this._hasPest = false;
      }
      
      public function get hasWeed() : Boolean
      {
         return this._hasWeed;
      }
      
      public function removeWeed() : void
      {
         this._hasWeed = false;
      }
      
      public function get expPlus() : Number
      {
         return this._mulExp;
      }
      
      public function get outputPlus() : Number
      {
         return this._mulOutput;
      }
      
      public function get magicOutput() : Number
      {
         return this._magicOutput;
      }
      
      public function expIncrease() : Boolean
      {
         return this._mulExp > 1;
      }
      
      public function outputIncrease() : Boolean
      {
         return this._mulOutput > 1 || this._magicOutput > 1;
      }
   }
}

