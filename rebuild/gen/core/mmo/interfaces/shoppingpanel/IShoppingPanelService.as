// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoppingpanel
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import mmo.interfaces.IService;
   
   public interface IShoppingPanelService extends IService
   {
      
      function setupShoppingButtons(param1:DisplayObjectContainer) : void;
      
      function showShoppingPanelSingle(param1:int, param2:int, param3:Sprite = null) : void;
   }
}

