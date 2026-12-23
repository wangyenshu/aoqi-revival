// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.exercisestrengthentower
{
   import mmo.interfaces.IInitService;
   
   public interface IExerciseStrengthenTower extends IInitService
   {
      
      function showTowerPanel(param1:int) : void;
      
      function showStrengthenIcon(param1:Number) : void;
      
      function showExerciseIcon(param1:Number) : void;
      
      function removeSIcon() : void;
      
      function removeEIcon() : void;
      
      function getTowerInfo() : Array;
   }
}

