// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.msg
{
   import flash.events.Event;
   
   public class MsgEvent extends Event
   {
      
      public static const MSG_CHANGED:String = "onMsgChanged";
      
      public static const MSG_OPENED:String = "onMsgOpened";
      
      public static const MSG_ACCEPTED:String = "onMsgAccepted";
      
      public static const MSG_REJECTED:String = "onMsgRejected";
      
      public var params:Object;
      
      public function MsgEvent(param1:String, param2:Object = null, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

