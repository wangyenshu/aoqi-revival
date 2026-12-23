// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.antiaddiction
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IInitService;
   
   public interface IAntiAddiction extends IInitService
   {
      
      function getAvailableTime() : int;
      
      function isOverHalfTime() : Boolean;
      
      function isHoliday() : Boolean;
      
      function stopAvailableTime() : void;
      
      function startAvailableTime() : void;
      
      function getOnlineTime() : int;
      
      function showAntiPanel(param1:String) : void;
      
      function maxAvailableTime() : int;
      
      function addTiredTip2Container(param1:Sprite, param2:Point = null) : void;
      
      function getOnlineTimeInSec() : int;
      
      function checkIsLimitOnlineTime() : Boolean;
   }
}

