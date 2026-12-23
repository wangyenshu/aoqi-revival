// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.scrollstrategy
{
   import flash.events.Event;
   import flash.geom.Rectangle;
   import mmo.loader.LoaderContainer;
   import mmo.play.player.PlayerManager;
   import mmo.play.scene.FocusObjectState;
   
   public class TrackCameraStrategy extends BaseScrollStrategy
   {
      
      private var _lastXState:int;
      
      private var _lastYState:int;
      
      public function TrackCameraStrategy()
      {
         super();
      }
      
      override public function activeStrategy() : void
      {
         if(_absScene == null)
         {
            throw new Error("RapidRollStrategy类实例在调用register方法前调用了activeStrategy方法");
         }
         if(_focusedObject == null)
         {
            _focusedObject = PlayerManager.getInstance().myPlayer;
         }
         _absScene.res.addEventListener(Event.ENTER_FRAME,this.onEnterFrame);
      }
      
      override public function dispose() : void
      {
         _absScene.res.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         var _loc2_:Rectangle = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(Math.abs(_focusedObject.x - _lastFocObjX) >= 3 || Math.abs(_focusedObject.y - _lastFocObjY) >= 3)
         {
            _loc2_ = _absScene.scrollRect;
            _loc3_ = this.getXState(_loc2_);
            _loc4_ = this.getYState(_loc2_);
            if(_loc3_ != FocusObjectState.IN_FREE_REGION)
            {
               _loc2_.x += _focusedObject.x - _lastFocObjX;
            }
            if(_loc4_ != FocusObjectState.IN_FREE_REGION)
            {
               _loc2_.y += _focusedObject.y - _lastFocObjY;
            }
            adjustScrollRect(_loc2_);
            this._lastFocObjX = this._focusedObject.x;
            this._lastFocObjY = this._focusedObject.y;
            this._lastXState = _loc3_;
            this._lastYState = _loc4_;
            if(_absScene.scrollRect.x != _loc2_.x || _absScene.scrollRect.y != _loc2_.y)
            {
               _absScene.scrollRect = _loc2_;
            }
         }
      }
      
      private function getXState(param1:Rectangle) : int
      {
         var _loc2_:Number = Number(LoaderContainer.instance.stage.stageWidth);
         if(_focusedObject.x > _lastFocObjX)
         {
            if(this._lastXState == FocusObjectState.HIT_RIGHT_EDGE || _focusedObject.x > param1.x + _loc2_ * (1 - srcollFactorHor))
            {
               return FocusObjectState.HIT_RIGHT_EDGE;
            }
            if(_absScene.scrollRect.x + _absScene.scrollRect.width >= _absScene.getSceneWidth())
            {
               return FocusObjectState.IN_FREE_REGION;
            }
         }
         if(_focusedObject.x < _lastFocObjX)
         {
            if(this._lastXState == FocusObjectState.HIT_LEFT_EDGE || _focusedObject.x < param1.x + _loc2_ * srcollFactorHor)
            {
               return FocusObjectState.HIT_LEFT_EDGE;
            }
            if(_absScene.scrollRect.x <= 0)
            {
               return FocusObjectState.IN_FREE_REGION;
            }
         }
         return FocusObjectState.IN_FREE_REGION;
      }
      
      private function getYState(param1:Rectangle) : int
      {
         var _loc2_:Number = Number(LoaderContainer.instance.stage.stageHeight);
         if(_focusedObject.y > _lastFocObjY)
         {
            if(this._lastYState == FocusObjectState.HIT_BUTTOM_EDGE || _focusedObject.y > param1.y + _loc2_ * (1 - srcollFactorVer))
            {
               return FocusObjectState.HIT_BUTTOM_EDGE;
            }
            if(_absScene.scrollRect.y + _absScene.scrollRect.height >= _absScene.getSceneHeight())
            {
               return FocusObjectState.IN_FREE_REGION;
            }
         }
         if(_focusedObject.y < _lastFocObjY)
         {
            if(this._lastYState == FocusObjectState.HIT_TOP_EDGE || _focusedObject.y < param1.y + _loc2_ * srcollFactorVer)
            {
               return FocusObjectState.HIT_TOP_EDGE;
            }
            if(_absScene.scrollRect.y <= 0)
            {
               return FocusObjectState.IN_FREE_REGION;
            }
         }
         return FocusObjectState.IN_FREE_REGION;
      }
   }
}

