// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.Event;
   import flash.events.MouseEvent;
   import mmo.loader.LoaderContainer;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.MovableEvent;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   
   public class CatchPetStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private var _target:IMovable;
      
      public function CatchPetStrategy(param1:IMovable)
      {
         super();
         this._target = param1;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         this.onTargetMoved(null);
         this._target.addEventListener(Event.REMOVED_FROM_STAGE,this.onTargetRemoved,false,0,true);
         this._target.addEventListener(MovableEvent.ARRIVED,this.onTargetMoved,false,0,true);
         this._controlItem.addEventListener(MovableEvent.ARRIVED,this.onArrived,false,0,true);
         LoaderContainer.instance.stage.addEventListener(MouseEvent.CLICK,this.onMouseClickBoard,true);
      }
      
      override public function dispose() : void
      {
         if(this._target != null)
         {
            this._target.removeEventListener(Event.REMOVED_FROM_STAGE,this.onTargetRemoved);
            this._target.removeEventListener(MovableEvent.ARRIVED,this.onTargetMoved);
         }
         if(this._controlItem != null)
         {
            this._controlItem.removeEventListener(MovableEvent.ARRIVED,this.onArrived);
         }
         LoaderContainer.instance.stage.removeEventListener(MouseEvent.CLICK,this.onMouseClickBoard,true);
         this._target = null;
         super.dispose();
      }
      
      private function onTargetRemoved(param1:Event) : void
      {
         this.dispose();
      }
      
      private function onTargetMoved(param1:MovableEvent) : void
      {
         var _loc2_:SceneInfo = SceneManager.getInstance().loadedSceneInfo as SceneInfo;
         var _loc3_:SceneBase = _loc2_.scene;
         if(!_loc3_.arridable(this._target.x,this._target.y))
         {
            return;
         }
         var _loc4_:Object = null;
         _loc4_ = this._controlItem.walkTo(this._target.x,this._target.y);
      }
      
      private function onMouseClickBoard(param1:MouseEvent) : void
      {
         PlayerManager.getInstance().myPlayer.setStrategy(new MouseControlStrategy());
      }
      
      private function onArrived(param1:MovableEvent) : void
      {
         PlayerManager.getInstance().myPlayer.setStrategy(new MouseControlStrategy());
      }
   }
}

