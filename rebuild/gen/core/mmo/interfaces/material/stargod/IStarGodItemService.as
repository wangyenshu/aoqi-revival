// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.stargod
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IStarGodItemService extends IMaterialService
   {
      
      function getStarGodItemById(param1:int) : StarGodItem;
      
      function getStarGodItemByName(param1:String) : StarGodItem;
      
      function getStarGodTypeData() : Object;
      
      function get GOLD_STARGOD_IDS() : Array;
      
      function get GOD_JOB_PET_STARGOD_IDS() : Array;
      
      function get RED_STARGOD_IDS() : Array;
      
      function get RED_STARGOD_LIMITED_IDS() : Array;
      
      function getMyItemById(param1:int) : UserStarGodItem;
      
      function getMyItemQuantityById(param1:int) : int;
   }
}

