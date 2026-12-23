// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondwish
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IGoldDiamondWishService extends IInitService
   {
      
      function showYunYingPanel(param1:int) : void;
      
      function addToWishList(param1:int, param2:int, param3:int = 0, param4:Function = null) : void;
      
      function getCheckOhterWishRes(param1:String, param2:Sprite) : void;
      
      function showEditMyWishPanel() : void;
      
      function getMyWishList(param1:Function) : void;
      
      function showOtherWishListPanel(param1:String) : void;
   }
}

