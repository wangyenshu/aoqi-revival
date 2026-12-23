// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import flash.events.Event;
   
   public class MovableEvent extends Event
   {
      
      public static const JUMPED:String = "onMovableJumped";
      
      public static const MOVE_PREPARED:String = "onMovePrepared";
      
      public static const MOVE_BEGIN:String = "onMoveBegin";
      
      public static const ARRIVED:String = "onMovableArrived";
      
      public static const CHANGED_DIRECTION:String = "onMovableChangedDirection";
      
      public static const CHANGED_SPEED:String = "onMovableChangedSpeed";
      
      public static const ON_VISIBLE_CHANGING:String = "onVisibleChanging";
      
      public static const ON_VISIBLE_CHANGED:String = "onVisibleChanged";
      
      private var _params:Object;
      
      private var _canceled:Boolean;
      
      public function MovableEvent(param1:String, param2:Object = null, param3:Boolean = false)
      {
         super(param1);
         this._params = param2;
         this._canceled = param3;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function set canceled(param1:Boolean) : void
      {
         this._canceled = param1;
      }
      
      public function get canceled() : Boolean
      {
         return this._canceled;
      }
      
      override public function clone() : Event
      {
         return new MovableEvent(this.type,this._params,this._canceled);
      }
   }
}

