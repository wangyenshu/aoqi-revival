// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userdata
{
   import flash.events.Event;
   
   public class UserDataEvent extends Event
   {
      
      public static const HISTORY_MAX_BATTLEPOWER_CHANGE:String = "history_max_battlepower_change";
      
      public var params:Object;
      
      public function UserDataEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

