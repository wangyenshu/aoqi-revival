// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.compatible
{
   import com.fairygui.event.StateChangeEvent;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   
   public class CompactEvent
   {
      
      public static const ENTER_FRAME:String = Event.ENTER_FRAME;
      
      public static const ADDED_TO_STAGE:String = Event.ADDED_TO_STAGE;
      
      public static const REMOVED_FROM_STAGE:String = Event.REMOVED_FROM_STAGE;
      
      public static const CHANGED:String = StateChangeEvent.CHANGED;
      
      public static const CLICK:String = MouseEvent.CLICK;
      
      public static const MOUSE_UP:String = MouseEvent.MOUSE_UP;
      
      public static const MOUSE_DOWN:String = MouseEvent.MOUSE_DOWN;
      
      public static const MOUSE_MOVE:String = MouseEvent.MOUSE_MOVE;
      
      public static const MOUSE_WHEEL:String = MouseEvent.MOUSE_WHEEL;
      
      public static const MOUSE_OVER:String = MouseEvent.MOUSE_OVER;
      
      public static const MOUSE_OUT:String = MouseEvent.MOUSE_OUT;
      
      public static const ROLL_OVER:String = MouseEvent.ROLL_OVER;
      
      public static const ROLL_OUT:String = MouseEvent.ROLL_OUT;
      
      public static const KEY_UP:String = KeyboardEvent.KEY_UP;
      
      public static const KEY_DOWN:String = KeyboardEvent.KEY_DOWN;
      
      public function CompactEvent()
      {
         super();
      }
   }
}

