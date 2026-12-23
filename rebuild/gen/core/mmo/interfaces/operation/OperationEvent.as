// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.operation
{
   import flash.events.Event;
   
   public class OperationEvent extends Event
   {
      
      public static const ON_PTOWER_INIT:String = "on_ptower_init";
      
      public static const ON_PTOWER_NOTIFY_DISPOSE:String = "on_ptower_notify_dispose";
      
      public static const ON_NOTIFY_BACK:String = "on_notify_back";
      
      public var params:Object;
      
      public function OperationEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new OperationEvent(this.type,this.params);
      }
   }
}

