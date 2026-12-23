// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.sequencehandle
{
   import flash.events.Event;
   
   public class SequenceHandleEvent extends Event
   {
      
      public static const NEXT:String = "next";
      
      public static const ALL_DONE:String = "allDone";
      
      public var params:Object;
      
      public var key:String;
      
      public function SequenceHandleEvent(param1:String, param2:String, param3:Object = null)
      {
         this.key = param2;
         this.params = param3;
         super(param1);
      }
   }
}

