// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.club
{
   import flash.events.Event;
   
   public class ClubServiceEvent extends Event
   {
      
      public static const UPATE_USER_CLUB_INFO:String = "UPATE_USER_CLUB_INFO";
      
      public var params:Object;
      
      public function ClubServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

