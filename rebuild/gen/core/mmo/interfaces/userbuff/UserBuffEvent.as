// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.userbuff
{
   import flash.events.Event;
   
   public class UserBuffEvent extends Event
   {
      
      public static const ON_USER_BUFF_CHANGED:String = "onUserBuffChanged";
      
      public static const SWITCH_USER_BUFF:String = "switchUserBuff";
      
      public var params:Object;
      
      public function UserBuffEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

