// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.item
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialViewContainer;
   
   public interface IItemService extends IMaterialService
   {
      
      function getItemById(param1:int) : Item;
      
      function getMyItemById(param1:int) : UserItem;
      
      function getItemViewById(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer;
      
      function getMyItemsByType(param1:int) : Array;
      
      function getEffectiveDayById(param1:int) : Object;
      
      function getDaysMap() : Array;
      
      function getMyItemQuantityById(param1:int) : int;
   }
}

