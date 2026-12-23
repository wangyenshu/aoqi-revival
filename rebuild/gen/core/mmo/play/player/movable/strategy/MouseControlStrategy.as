// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable.strategy
{
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.getTimer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.helper.ClickedSymbolHelper;
   
   public class MouseControlStrategy extends AbstractMovingStrategy implements IMovingStrategy
   {
      
      private static const MOUSE_CLICK_INTERVAL:int = 500;
      
      private static const DIR_MAP:Object = {
         "uu":"ru",
         "ru":"ru",
         "dd":"rd",
         "rd":"rd",
         "rr":"rd",
         "ll":"ld",
         "ld":"ld",
         "lu":"lu",
         "dance":"rd"
      };
      
      private static const NEXT_DIR:Object = {
         "lu":"ru",
         "ru":"rd",
         "rd":"ld",
         "ld":"lu"
      };
      
      private static const PREV_DIR:Object = {
         "lu":"ld",
         "ru":"lu",
         "rd":"ru",
         "ld":"rd"
      };
      
      private var _mouseClickTime:uint;
      
      public function MouseControlStrategy()
      {
         super();
         this._mouseClickTime = 0;
      }
      
      override public function setControlItem(param1:IMovable) : void
      {
         super.setControlItem(param1);
         LayerManager.getBaseScene().addEventListener(MouseEvent.CLICK,this.onMouseClickBoard,false,0,true);
         LayerManager.stage.addEventListener(KeyboardEvent.KEY_UP,this.onKeyUp,false,0,true);
      }
      
      override public function dispose() : void
      {
         LayerManager.getBaseScene().removeEventListener(MouseEvent.CLICK,this.onMouseClickBoard);
         LayerManager.stage.removeEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
         super.dispose();
      }
      
      private function onMouseClickBoard(param1:MouseEvent) : void
      {
         var _loc2_:uint = uint(getTimer());
         if(this._mouseClickTime > 0)
         {
            if(_loc2_ - this._mouseClickTime < MOUSE_CLICK_INTERVAL)
            {
               return;
            }
         }
         this._mouseClickTime = _loc2_;
         var _loc3_:SceneInfo = SceneManager.getInstance().loadedSceneInfo as SceneInfo;
         var _loc4_:SceneBase = _loc3_.scene;
         var _loc5_:Point = _loc4_.localPointToScene(new Point(param1.stageX,param1.stageY));
         if(PlayerManager.getInstance().myPlayer.isFreelyMove == false && !_loc4_.arridable(_loc5_.x,_loc5_.y))
         {
            return;
         }
         var _loc6_:Object = null;
         var _loc7_:Point = _loc4_.localPointToScene(new Point(param1.stageX,param1.stageY));
         _loc6_ = this._controlItem.walkTo(_loc7_.x,_loc7_.y);
         if(_loc6_ != null)
         {
            ClickedSymbolHelper.addClickedSymbol();
         }
      }
      
      private function onKeyUp(param1:KeyboardEvent) : void
      {
         var _loc3_:String = null;
         if(this._mouseClickTime > 0 && getTimer() - this._mouseClickTime < MOUSE_CLICK_INTERVAL)
         {
            return;
         }
         if(this._controlItem.isMoving())
         {
            return;
         }
         var _loc2_:IDressily = this._controlItem as IDressily;
         if(_loc2_ == null)
         {
            return;
         }
         if(!(this._controlItem is PlayerBase))
         {
            return;
         }
         var _loc4_:String = ActionCodeHelper.getDirectionFromAction(_loc2_.currentAction());
         if(_loc2_.currentAction() == "dance")
         {
            _loc4_ = "dance";
         }
      }
   }
}

