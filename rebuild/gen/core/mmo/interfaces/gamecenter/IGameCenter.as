// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gamecenter
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IGameCenter extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showBeInvitedPanel() : void;
      
      function leaveCenter() : void;
      
      function setChatSprite(param1:int, param2:Sprite, param3:Boolean = true) : void;
      
      function getChatSpriteWithCallback(param1:Function, param2:int, param3:int = -1, param4:Boolean = true) : void;
      
      function addChatSprite(param1:Sprite, param2:Number, param3:Number, param4:int, param5:int = -1, param6:Boolean = true) : Sprite;
      
      function getGameCenterInfo(param1:Function) : void;
      
      function showGameResult(param1:Array) : void;
      
      function sendMsg(param1:String) : void;
      
      function sendFace(param1:int) : void;
   }
}

