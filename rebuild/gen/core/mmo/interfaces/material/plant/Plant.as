// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.plantseed.IPlantSeedService;
   import mmo.interfaces.material.plantseed.PlantSeed;
   
   public class Plant extends Material
   {
      
      private var _seedService:IPlantSeedService;
      
      private var _seedId:int;
      
      private var _outputId:int;
      
      public function Plant(param1:int, param2:int, param3:int, param4:String, param5:String)
      {
         super(param1,MaterialTypes.PLANT,param4,0,0,false,0,false,0,param5);
         this._seedId = param2;
         this._outputId = param3;
         this._seedService = ServiceContainer.getService(IPlantSeedService);
      }
      
      public function getPlantId() : int
      {
         return this.id;
      }
      
      public function getSeedId() : int
      {
         return this._seedId;
      }
      
      public function get outputId() : int
      {
         return this._outputId;
      }
      
      public function get growSeason() : int
      {
         var _loc1_:PlantSeed = this._seedService.getSeedById(this._seedId);
         return _loc1_.growSeason;
      }
      
      public function get needTime() : int
      {
         var _loc1_:PlantSeed = this._seedService.getSeedById(this._seedId);
         return _loc1_.needTime;
      }
      
      public function get gainExp() : int
      {
         var _loc1_:PlantSeed = this._seedService.getSeedById(this._seedId);
         return _loc1_.gainExp;
      }
      
      public function get expectOutput() : int
      {
         var _loc1_:PlantSeed = this._seedService.getSeedById(this._seedId);
         return _loc1_.expectOutput;
      }
   }
}

