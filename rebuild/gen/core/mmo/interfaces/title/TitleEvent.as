// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.title
{
   import flash.events.Event;
   
   public class TitleEvent extends Event
   {
      
      public static const ON_TITEL_CHANGE:* = "onTitleChange";
      
      public static const ON_GREAT_TITLE:* = "ONGREATTITLE";
      
      public var params:Object;
      
      public function TitleEvent(param1:String, param2:Object = null)
      {
         super(param1,false,false);
         this.params = param2;
      }
   }
}

