// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.redpoint
{
   import flash.events.Event;
   
   public class RedPointEvent extends Event
   {
      
      public static const RPE_GroupUpdated:String = "RPE_GroupUpdated";
      
      public static const RPE_NodeUpdated:String = "RPE_NodeUpdated";
      
      public var params:*;
      
      public function RedPointEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

