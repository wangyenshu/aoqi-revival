// 2014: decompiled from catalog_formationcatalog_formationcatalog2.swf, a file of 2014 that keeps a copy of Adobe's Flash components (the 2014 library/uiskin, which held them, is lost), taken by tools/gen_core.py.
package fl.events
{
   import flash.events.Event;
   
   public class ComponentEvent extends Event
   {
      
      public static const BUTTON_DOWN:String = "buttonDown";
      
      public static const LABEL_CHANGE:String = "labelChange";
      
      public static const HIDE:String = "hide";
      
      public static const SHOW:String = "show";
      
      public static const RESIZE:String = "resize";
      
      public static const MOVE:String = "move";
      
      public static const ENTER:String = "enter";
      
      public function ComponentEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function toString() : String
      {
         return formatToString("ComponentEvent","type","bubbles","cancelable");
      }
      
      override public function clone() : Event
      {
         return new ComponentEvent(type,bubbles,cancelable);
      }
   }
}

