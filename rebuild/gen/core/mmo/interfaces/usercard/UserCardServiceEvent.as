// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.usercard
{
   import flash.events.Event;
   
   public class UserCardServiceEvent extends Event
   {
      
      public static const OPEN_USERCARD:String = "open_usercard";
      
      public static const CLICK_PACKAGE:String = "click_package";
      
      public static const CLICK_CLOTHES:String = "click_clothes";
      
      public static const CLOSE_USERCARD:String = "close_usercard";
      
      public var params:Object;
      
      public function UserCardServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

