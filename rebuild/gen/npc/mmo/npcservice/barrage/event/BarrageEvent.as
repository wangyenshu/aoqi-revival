// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage.event
{
   import flash.events.Event;
   
   public class BarrageEvent extends Event
   {
      
      public static const ON_DIALOG_START:String = "onDialogStart";
      
      public static const ON_DIALOG_END:String = "onDialogEnd";
      
      public static const BEFORE_DIALOG_START:String = "beforeDialogStart";
      
      private var _params:Object;
      
      public function BarrageEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

