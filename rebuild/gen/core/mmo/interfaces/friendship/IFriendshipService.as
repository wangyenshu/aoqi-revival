// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.friendship
{
   import mmo.interfaces.IInitService;
   
   public interface IFriendshipService extends IInitService
   {
      
      function showShopPanel() : void;
      
      function viewSharedGift(param1:String, param2:String, param3:String) : void;
      
      function showFriendshipCollection(param1:String = null) : void;
      
      function showRecvGiftPanel() : void;
      
      function hasNewGift() : Boolean;
   }
}

