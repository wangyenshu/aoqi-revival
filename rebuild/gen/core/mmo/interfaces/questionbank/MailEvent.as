// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.questionbank
{
   import flash.events.Event;
   
   public class MailEvent extends Event
   {
      
      public static const UnreadMailChange:String = "unreadmailchange";
      
      public var params:Object;
      
      public function MailEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

