// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   
   public class PetCatchPlayerStrategy extends RoundPointStrategy
   {
      
      internal var player:IMovable;
      
      private var _limitX:int;
      
      private var _callback:Function;
      
      private var isListeningIn:Boolean = false;
      
      private var isCatching:Boolean = false;
      
      private var isFirst:Boolean = true;
      
      public function PetCatchPlayerStrategy(param1:int, param2:Point, param3:Number, param4:Function, param5:int = 0, param6:int = 0)
      {
         super(param2,param3,param5,param6);
         this._limitX = param1;
         this._callback = param4;
         this.player = PlayerManager.getInstance().myPlayer;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this.player.addEventListener(MovableEvent.MOVE_BEGIN,this.onMoveBegin);
      }
      
      private function onMoveBegin(param1:MovableEvent) : void
      {
         if(this.player != null && this.player.destX > this._limitX)
         {
            if(!this.isCatching)
            {
               if(!this.isListeningIn)
               {
                  this.isListeningIn = true;
                  this.player.addEventListener(Event.ENTER_FRAME,this.listenPlayerIn);
               }
            }
         }
      }
      
      private function listenPlayerIn(param1:Event) : void
      {
         if(this.isFirst)
         {
            this.isFirst = false;
            this._callback.apply();
         }
         if(this.player != null && this.player.x > this._limitX)
         {
            this.player.removeEventListener(Event.ENTER_FRAME,this.listenPlayerIn);
            this.isListeningIn = false;
            this.isCatching = true;
            if(this._timer != null)
            {
               this._timer.stop();
            }
            this._controlItem.walkTo(this.player.x,this.player.y);
            this.player.addEventListener(Event.ENTER_FRAME,this.listenPlayerOut);
         }
      }
      
      private function listenPlayerOut(param1:Event) : void
      {
         this._controlItem.walkTo(this.player.x,this.player.y);
         if(this.player != null && this.player.x <= this._limitX)
         {
            this.player.removeEventListener(Event.ENTER_FRAME,this.listenPlayerOut);
            this._controlItem.stop();
            this.isCatching = false;
            if(this._timer != null)
            {
               this._timer.start();
            }
         }
      }
      
      override public function dispose() : void
      {
         this.player.removeEventListener(MovableEvent.MOVE_BEGIN,this.onMoveBegin);
         this.player.removeEventListener(Event.ENTER_FRAME,this.listenPlayerOut);
         super.dispose();
         this.player = null;
      }
   }
}

