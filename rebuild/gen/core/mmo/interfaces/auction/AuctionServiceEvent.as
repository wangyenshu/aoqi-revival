// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.auction
{
   import flash.events.Event;
   
   public class AuctionServiceEvent extends Event
   {
      
      public static const ACCEPT_CARGO_STATE_CHANGE:String = "ACCEPT_CARGO_STATE_CHANGE";
      
      public static const ADD_AUCTION_ITEM:String = "add_auction_item";
      
      public static const BUY_AUCTION_ITEM:String = "buy_auction_item";
      
      private var _params:Object;
      
      public function AuctionServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

