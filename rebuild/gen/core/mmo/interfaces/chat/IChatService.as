// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.chat
{
   import com.fairygui.GObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.chat.info.ChatInfo;
   
   public interface IChatService extends IInitService
   {
      
      function getChatPanel(param1:int = 1, param2:int = -1, param3:Boolean = false, param4:Function = null) : Sprite;
      
      function getChatPanelG(param1:int = 1, param2:int = -1, param3:Boolean = false, param4:Function = null) : GObject;
      
      function appendChatInfo(param1:ChatInfo) : void;
      
      function showSharePanel(param1:int, param2:Object) : void;
      
      function showFacePanel(param1:Number, param2:Number, param3:Function = null) : *;
      
      function showWorldChatPanel(param1:int = 1, param2:String = "", param3:Function = null, param4:String = "", param5:Boolean = false, param6:Boolean = false) : void;
      
      function showZoneChatPanel(param1:String = "", param2:Function = null) : void;
      
      function getChatSendMsgModule(param1:MovieClip, param2:int = -1, param3:Point = null, param4:int = 1) : IDispose;
      
      function getChatRecvMsgModule(param1:MovieClip, param2:int = -1, param3:int = 1) : IDispose;
      
      function coverFaceId(param1:String) : String;
      
      function recoverFaceId(param1:String) : String;
   }
}

