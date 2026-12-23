// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.tabhost
{
   import flash.events.Event;
   
   public class TabHostEvent extends Event
   {
      
      public static const ON_TAB_CHANGE:String = "ON_TAB_CHANGE";
      
      public static const ON_CLICK_SAME_TAB:String = "ON_CLICK_SAME_TAB";
      
      private var params:Object;
      
      public function TabHostEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      public function getParams() : Object
      {
         return this.params;
      }
   }
}

