// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.notify
{
   import flash.events.Event;
   
   public class NotifyServiceEvent extends Event
   {
      
      public static const onNotifyClick:* = "onNotifyClick";
      
      public static const onNotifyCountChange:* = "onNotifyCountChange";
      
      public static const onMailCountChange:* = "onMailCountChange";
      
      public static const onNotifyGuide:* = "onNotifyGuide";
      
      public var params:Object;
      
      public function NotifyServiceEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new NotifyServiceEvent(this.type,this.params);
      }
      
      override public function toString() : String
      {
         return formatToString("NotifyServiceEvent","type","bubbles","cancelable","eventPhase","params");
      }
   }
}

