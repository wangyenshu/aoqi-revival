// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import mmo.common.DisplayUtil;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.play.player.dressily.Dressily;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.strategy.MouseControlStrategy;
   import mmo.play.player.sceneplayer.focus.PlayerFocusManager;
   import mmo.play.player.sceneplayer.observer.ActionObserver;
   import mmo.play.player.talkable.ITalkable;
   import mmo.play.player.talkable.Talkable;
   import mmo.play.ride.RidePet;
   
   public class ScenePlayer extends Player implements IMovable, IDressily, ITalkable
   {
      
      private const DefaultFocusArea:Rectangle = new Rectangle(-44,-88,88,88);
      
      private var focusArea:Rectangle;
      
      private var _focusManager:PlayerFocusManager;
      
      private var _tempDressily:IDressily;
      
      private var _ridePet:RidePet;
      
      public function ScenePlayer(param1:String, param2:Dictionary = null, param3:Boolean = true, param4:Boolean = true)
      {
         super(param1,param3,param4);
         var _loc5_:IDressily = this.getDressily(this,param2);
         this.setDressily(_loc5_);
         this.avatarOffset = new Point(0,-30);
         this.registerObserver(new ActionObserver(_loc5_));
         var _loc6_:ITalkable = new Talkable(this);
         this.setTalkable(_loc6_);
         DisplayUtil.setMouseEnabled(this,true,true);
         DisplayUtil.setMouseEnabled(this.avatarSprite,false,false);
         this.focusArea = this.getFocusArea();
         this._focusManager = new PlayerFocusManager(this,this.focusArea);
      }
      
      public function get ridePet() : RidePet
      {
         return this._ridePet;
      }
      
      public function get focusManager() : PlayerFocusManager
      {
         return this._focusManager;
      }
      
      protected function getFocusArea() : Rectangle
      {
         return this.DefaultFocusArea;
      }
      
      public function inFocusArea(param1:int, param2:Number) : Boolean
      {
         var _loc3_:Point = this.globalToLocal(new Point(param1,param2));
         if(_loc3_.x >= this.focusArea.left && _loc3_.x <= this.focusArea.right && _loc3_.y >= this.focusArea.top && _loc3_.y <= this.focusArea.bottom)
         {
            if(this.tempDressily != null)
            {
               return this.tempDressily.avatarSprite.hitTestPoint(param1,param2,true);
            }
            return this.avatarSprite.hitTestPoint(param1,param2,true);
         }
         return false;
      }
      
      final public function set tempDressily(param1:IDressily) : void
      {
         this._tempDressily = param1;
         if(param1 != null)
         {
            Sprite(param1.avatarSprite).mouseChildren = false;
            this.resetTopSprites(true);
         }
      }
      
      final public function get tempDressily() : IDressily
      {
         return this._tempDressily;
      }
      
      override internal function resetTopSprites(param1:Boolean = false, param2:Number = NaN) : void
      {
         if(this._tempDressily != null && this._tempDressily.avatarSprite != null)
         {
            param2 = this._tempDressily.top;
         }
         super.resetTopSprites(true,param2);
      }
      
      public function ride(param1:RidePet) : void
      {
         if(this.isDisposed)
         {
            return;
         }
         this.movability = false;
         var _loc2_:int = -1;
         var _loc3_:int = -1;
         if(this.isMoving())
         {
            _loc2_ = this.destX;
            _loc3_ = this.destY;
            this.stop();
         }
         this._ridePet = param1;
         this._ridePet.walkSpeedScale = this.walkSpeedScale;
         this._ridePet.x = this.x;
         this._ridePet.y = this.y;
         var _loc4_:int = this.parent.getChildIndex(this);
         this.parent.addChildAt(this._ridePet,_loc4_);
         this.parent.removeChild(this);
         this.moveController.follow(this._ridePet,true);
         this._ridePet.addPlayer(this);
         this.removeObserver(ActionObserver.NAME);
         this.setSymbolVisible(false);
         if(this.getName() == UserInfo.userName)
         {
            this.setStrategy(null);
            this._ridePet.setStrategy(new MouseControlStrategy());
            this._ridePet.addSelfSymbol();
         }
         if(_loc2_ != -1)
         {
            this._ridePet.moveTo(_loc2_,_loc3_);
         }
      }
      
      override protected function onDressCompleted() : void
      {
         if(this._ridePet != null)
         {
            this.dressily.action("l" + this._ridePet.currentAction().slice(1));
         }
      }
      
      public function unRide() : void
      {
         if(this.isDisposed)
         {
            return;
         }
         if(this._ridePet == null)
         {
            return;
         }
         this.moveController.unFollow(this._ridePet);
         var _loc1_:Point = new Point(this._ridePet.x,this._ridePet.y);
         this._ridePet.stop();
         this.x = _loc1_.x;
         this.y = _loc1_.y;
         var _loc2_:int = this._ridePet.parent.getChildIndex(this._ridePet);
         this._ridePet.parent.addChildAt(this,_loc2_);
         this.stop();
         this.registerObserver(new ActionObserver(this.dressily));
         this.setSymbolVisible(true);
         if(this.getName() == UserInfo.userName)
         {
            this.setStrategy(new MouseControlStrategy());
            this._ridePet.setStrategy(null);
            this.addSelfSymbol();
         }
         this.movability = true;
         this.scaleX = 1;
         this.scaleY = 1;
         this.dressily.action(this._ridePet.currentAction().slice(0,3) + "n");
         this._ridePet.dispose();
         this._ridePet = null;
      }
      
      private function setSymbolVisible(param1:Boolean) : *
      {
         if(this.selfSymbol != null)
         {
            this.selfSymbol.visible = param1;
         }
         if(this.shadowSymbol != null)
         {
            this.shadowSymbol.visible = param1;
         }
         this.nameSprite.visible = param1;
      }
      
      override public function localToGlobal(param1:Point) : Point
      {
         if(this._ridePet != null)
         {
            return this._ridePet.localToGlobal(param1);
         }
         return super.localToGlobal(param1);
      }
      
      protected function getDressily(param1:Sprite, param2:Dictionary) : IDressily
      {
         var _loc3_:AvatarInfo = new AvatarInfo();
         _loc3_.setAvatarInfoWithString("1");
         var _loc4_:IDressily = new Dressily(param2,_loc3_);
         this.addChild(_loc4_.avatarSprite);
         return _loc4_;
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._ridePet))
         {
            this.moveController.unFollow(this._ridePet);
            this._ridePet.dispose();
            this._ridePet = null;
         }
         this._focusManager.dispose();
         this._focusManager = null;
         super.dispose();
         if(this._tempDressily != null)
         {
            this._tempDressily.dispose();
            this._tempDressily = null;
         }
      }
   }
}

