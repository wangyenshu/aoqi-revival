// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.resource
{
   import flash.events.Event;
   
   public class ResourceServiceEvent extends Event
   {
      
      public static const onInited:String = "onInited";
      
      public function ResourceServiceEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

