// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.observer
{
   import flash.events.Event;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.util.constants.EventListenerPriority;
   
   public class ActionObserver implements IPlayerObserver
   {
      
      public static const NAME:String = "ActionObserver";
      
      private var _dressilyContent:IDressily;
      
      public function ActionObserver(param1:IDressily)
      {
         super();
         this._dressilyContent = param1;
      }
      
      public function getName() : String
      {
         return NAME;
      }
      
      public function getEventList() : Array
      {
         return [MovableEvent.ARRIVED,MovableEvent.CHANGED_DIRECTION,MovableEvent.JUMPED];
      }
      
      public function getPriority() : int
      {
         return EventListenerPriority.ONE;
      }
      
      public function onPlayerEvent(param1:Event) : void
      {
         switch(param1.type)
         {
            case MovableEvent.CHANGED_DIRECTION:
               this.onChangedDirection(param1 as MovableEvent);
               break;
            case MovableEvent.ARRIVED:
            case MovableEvent.JUMPED:
               this.onArrived(param1 as MovableEvent);
         }
      }
      
      public function dispose() : void
      {
         this._dressilyContent = null;
      }
      
      private function onChangedDirection(param1:MovableEvent) : void
      {
         var _loc2_:IMovable = param1.target as IMovable;
         var _loc3_:int = int(param1.params.x);
         var _loc4_:int = int(param1.params.y);
         var _loc5_:String = ActionCodeHelper.getMoveActionFromCoord(_loc3_ - _loc2_.x,_loc4_ - _loc2_.y,this._dressilyContent.getMovingState());
         if(_loc5_ == this._dressilyContent.currentAction())
         {
            return;
         }
         this._dressilyContent.action(_loc5_);
      }
      
      private function onArrived(param1:MovableEvent) : void
      {
         var _loc2_:String = this._dressilyContent.currentAction();
         if(_loc2_ != null && _loc2_.length > 2)
         {
            _loc2_ = ActionCodeHelper.getStandActionFromAction(_loc2_,this._dressilyContent.getMovingState());
            this._dressilyContent.action(_loc2_);
         }
      }
   }
}

