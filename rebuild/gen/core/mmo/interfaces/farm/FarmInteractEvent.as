// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm
{
   import flash.events.Event;
   
   public class FarmInteractEvent extends Event
   {
      
      public static const onDataInited:String = "ONDATAINITED";
      
      public var params:Object;
      
      public function FarmInteractEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

