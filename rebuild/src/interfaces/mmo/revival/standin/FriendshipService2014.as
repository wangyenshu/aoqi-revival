// REVIVAL: a stand-in written by tools/gen_standins.py: 友谊 gifts of later years: none; the 好友 panel asks for it
package mmo.revival.standin
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.friendship.IFriendshipService;

   public class FriendshipService2014 extends EventDispatcher implements IFriendshipService
   {
      public function FriendshipService2014()
      {
         super();
      }

      public function init() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showShopPanel() : void
      {
      }

      public function viewSharedGift(param1:String, param2:String, param3:String) : void
      {
      }

      public function showFriendshipCollection(param1:String = null) : void
      {
      }

      public function showRecvGiftPanel() : void
      {
      }

      public function hasNewGift() : Boolean
      {
         return false;
      }
   }
}
