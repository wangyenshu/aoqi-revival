// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fish
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IFishService extends IMaterialService
   {
      
      function getFishById(param1:int) : Fish;
      
      function getMyFishById(param1:int) : UserFish;
      
      function getMyFish() : Array;
      
      function getFishCombination(param1:int) : FishCombination;
      
      function getFishCombinationQuantity(param1:int) : int;
   }
}

