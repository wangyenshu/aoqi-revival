// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buyback
{
   import flash.display.Sprite;
   import mmo.interfaces.IService;
   
   public interface IBuyBackService extends IService
   {
      
      function showBuyBackPanel() : void;
      
      function showBuyBackNormalPanel(param1:Sprite, param2:Function, param3:int) : void;
   }
}

