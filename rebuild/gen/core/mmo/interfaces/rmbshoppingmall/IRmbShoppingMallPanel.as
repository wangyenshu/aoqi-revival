// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rmbshoppingmall
{
   import flash.display.MovieClip;
   import mmo.interfaces.IShowPanel;
   
   public interface IRmbShoppingMallPanel extends IShowPanel
   {
      
      function showRmbShoppingMallPanel(param1:int = 0, param2:int = 0) : void;
      
      function showBuyPetPanel(param1:int, param2:Function = null, param3:MovieClip = null) : void;
      
      function showBuyPetBagPanel(param1:int, param2:Function = null, param3:MovieClip = null) : void;
   }
}

