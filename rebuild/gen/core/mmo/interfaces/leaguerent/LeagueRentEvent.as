// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.leaguerent
{
   import flash.events.Event;
   
   public class LeagueRentEvent extends Event
   {
      
      public static const HIRE_PETS_CHANGED:String = "league_rent_hire_pets_changed";
      
      public static const HIRE_SKINS_CHANGED:String = "league_rent_hire_skins_changed";
      
      public static const MY_LISTINGS_INVALIDATED:String = "league_rent_my_listings_invalidated";
      
      public static const MARKET_INVALIDATED:String = "league_rent_market_invalidated";
      
      public static const MARKET_UNAVAILABLE:String = "league_rent_market_unavailable";
      
      public function LeagueRentEvent(param1:String)
      {
         super(param1);
      }
      
      override public function clone() : Event
      {
         return new LeagueRentEvent(type);
      }
   }
}

