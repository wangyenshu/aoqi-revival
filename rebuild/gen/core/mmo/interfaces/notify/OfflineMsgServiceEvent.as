// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.notify
{
   import flash.events.Event;
   
   public class OfflineMsgServiceEvent extends Event
   {
      
      public static const onGetMessage:* = "onGetMessage";
      
      public static const onGetAllMessages:* = "onGetAllMessages";
      
      public var msg:OfflineMessage;
      
      private var msgTye:MessageType;
      
      public function OfflineMsgServiceEvent(param1:String, param2:OfflineMessage = null)
      {
         super(param1);
         this.msg = param2;
      }
      
      override public function clone() : Event
      {
         return new OfflineMsgServiceEvent(this.type,this.msg);
      }
      
      override public function toString() : String
      {
         return formatToString("OfflineMsgServiceEvent","type","bubbles","cancelable","eventPhase","msg");
      }
   }
}

