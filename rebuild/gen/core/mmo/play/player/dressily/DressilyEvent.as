// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily
{
   import flash.events.Event;
   
   public final class DressilyEvent extends Event
   {
      
      public static const ACTION_BEGIN:String = "onActionBegin";
      
      public static const DRESS_COMPLETED:String = "onDressCompleted";
      
      public static const onRender:String = "onRender";
      
      private var _params:Object;
      
      public function DressilyEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new DressilyEvent(this.type,this._params);
      }
   }
}

