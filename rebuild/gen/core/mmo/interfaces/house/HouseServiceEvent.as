// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import flash.events.Event;
   
   public class HouseServiceEvent extends Event
   {
      
      public static const onPreDecorated:String = "onPreDecorated";
      
      public static const onDecorated:String = "onDecorated";
      
      public static const ON_VIEW_START_EDIT:String = "ON_VIEW_START_EDIT";
      
      public static const ON_VIEW_END_EDIT:String = "ON_VIEW_END_EDIT";
      
      public var params:Object;
      
      public function HouseServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

