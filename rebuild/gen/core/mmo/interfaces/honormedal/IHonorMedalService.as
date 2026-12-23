// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.honormedal
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IHonorMedalService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function getMyTotalHonorValue() : int;
      
      function getMyMedalNum() : int;
      
      function renderMyShowedMedal(param1:Sprite, param2:Object = null) : void;
      
      function chooseMedalShowInUserCard(param1:int, param2:Function) : void;
      
      function hasNewOnlineAchievement() : Boolean;
      
      function getMedalDetails(param1:int) : Object;
      
      function loadMedalIcon(param1:int, param2:Function) : void;
   }
}

