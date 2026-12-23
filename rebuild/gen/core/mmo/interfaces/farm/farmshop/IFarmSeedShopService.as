// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm.farmshop
{
   import mmo.interfaces.IService;
   import mmo.interfaces.material.plantseed.PlantSeed;
   
   public interface IFarmSeedShopService extends IService
   {
      
      function showShopPanel() : void;
      
      function showBuyPanel(param1:PlantSeed) : void;
      
      function showLimitBuyPanel(param1:PlantSeed, param2:int, param3:Function, param4:*) : void;
   }
}

