// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragoncity
{
   import mmo.interfaces.IService;
   
   public interface IDragonCityService extends IService
   {
      
      function showDragonCityMap() : void;
      
      function showDragonCityTreasure(param1:int) : void;
      
      function showGuideTreasurePanel() : void;
      
      function showTaskPanel(param1:int = 1) : void;
      
      function showNewExploration() : void;
   }
}

