// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.watchstars
{
   import mmo.interfaces.IInitService;
   
   public interface IWatchStarsService extends IInitService
   {
      
      function isWaitingTime() : Boolean;
      
      function updateInfo(param1:*, param2:Function = null) : void;
      
      function buyCDTime(param1:*, param2:Function = null) : void;
      
      function sendShinedStars(param1:*, param2:int, param3:Function = null) : void;
      
      function getPrize(param1:*, param2:Function = null) : void;
      
      function getCDTime() : Number;
      
      function isOnWatchStarsTime() : Boolean;
      
      function showWatchStarsPanel(param1:Function = null) : void;
      
      function showClearCDTimePanel(param1:Function = null) : void;
   }
}

