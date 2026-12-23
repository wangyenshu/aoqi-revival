// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fishitem
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IFishItemService extends IMaterialService
   {
      
      function getFishItemById(param1:int) : FishItem;
      
      function getMyFishItemById(param1:int) : UserFishItem;
      
      function getMyFishItems() : Array;
   }
}

