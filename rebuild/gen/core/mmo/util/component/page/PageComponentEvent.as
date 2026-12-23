// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.page
{
   import flash.events.Event;
   
   public class PageComponentEvent extends Event
   {
      
      public static const ON_PAGE_CHANGE:String = "ON_PAGE_CHANGE";
      
      public var params:Object;
      
      public function PageComponentEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new PageComponentEvent(this.type,this.params);
      }
      
      override public function toString() : String
      {
         return formatToString("PageComponentEvent","type","bubbles","cancelable","eventPhase","params");
      }
   }
}

