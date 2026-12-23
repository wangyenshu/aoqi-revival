// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.controlbar
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IControlBarService extends IInitService
   {
      
      function showControlBar() : void;
      
      function hideControlBar() : void;
      
      function lightIcon(param1:String, param2:Boolean = true) : void;
      
      function getQiQiContainer() : Sprite;
      
      function showIconBar() : void;
      
      function hideIconBar() : void;
      
      function setIconBarPlaceName(param1:String) : void;
      
      function addSideBar() : void;
      
      function removeSideBar() : void;
      
      function showSideBar() : void;
      
      function hideSideBar() : void;
      
      function getControBar() : Sprite;
      
      function showHonormedalPanel() : void;
      
      function updateBarState() : void;
      
      function showAcivityIcons() : void;
      
      function hideAcivityIcons() : void;
      
      function showPopupIcons(param1:int) : void;
      
      function hidePopupIcons(param1:int) : void;
      
      function showChatPanel(param1:String = "") : void;
      
      function closeChatPanel() : void;
      
      function get baixingContainer() : Sprite;
   }
}

