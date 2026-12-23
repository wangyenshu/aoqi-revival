// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.flower
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IFlowerService extends IMaterialService
   {
      
      function getFlowerById(param1:int) : Flower;
      
      function getMyFlowerById(param1:int) : UserFlower;
      
      function getMyFlowers() : Array;
      
      function getMyFlowerQuantityById(param1:int) : int;
   }
}

