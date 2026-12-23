// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.systemmessage
{
   import flash.events.Event;
   
   public class SystemMsgEvent extends Event
   {
      
      public var params:Object;
      
      public function SystemMsgEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

