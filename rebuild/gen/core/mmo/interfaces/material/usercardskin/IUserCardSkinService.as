// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.usercardskin
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialViewContainer;
   
   public interface IUserCardSkinService extends IMaterialService
   {
      
      function getCurSkinId() : int;
      
      function setCurSkinId(param1:int) : void;
      
      function getAllItem() : Array;
      
      function getItem(param1:int) : UserCardSkinItem;
      
      function getTinyView(param1:int, param2:ApplicationDomain = null, param3:int = 0, param4:int = 0) : MaterialViewContainer;
   }
}

