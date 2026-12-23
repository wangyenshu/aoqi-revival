// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.achievement
{
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IInitService;
   
   public interface IAchievementService extends IEventDispatcher, IInitService
   {
      
      function showMainPanel() : void;
      
      function showMainPanelOfOtherUser(param1:String) : void;
      
      function getSumPoints() : int;
      
      function getSumPointsOfOtherUser(param1:String, param2:Function) : void;
      
      function getDefine(param1:int) : AchievementDefine;
      
      function getData(param1:int) : AchievementData;
      
      function getClothesNum(param1:String, param2:Function) : void;
   }
}

