// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.utils.Dictionary;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.AvatarEvent;
   import mmo.interfaces.avatar.AvatarProxyEvent;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.ISceneAvatarProxy;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.play.player.dressily.mstate.IMovingState;
   import mmo.play.player.dressily.mstate.MovingStateFactory;
   
   public class Dressily extends EventDispatcher implements IDressily
   {
      
      private var _avatarSprite:Sprite;
      
      protected var _avatarProxy:ISceneAvatarProxy;
      
      private var _forbiddenAction:Dictionary;
      
      private var _movingState:IMovingState;
      
      private var _tempAvatarInfo:AvatarInfo;
      
      public function Dressily(param1:Dictionary = null, param2:AvatarInfo = null)
      {
         super();
         this._movingState = MovingStateFactory.NORMAL;
         this._forbiddenAction = param1;
         this.initAvatarProxy();
         this.setDefaultAvatar(param2);
      }
      
      public function get top() : Number
      {
         return this._avatarProxy.top;
      }
      
      final public function get avatarSprite() : DisplayObject
      {
         return this._avatarSprite;
      }
      
      final public function setMovingState(param1:IMovingState, param2:Boolean = true) : void
      {
         this._movingState = param1;
         this._avatarProxy.setMoveType(param1.state);
         if(param2)
         {
            this.action(this.defaultAction());
         }
      }
      
      final public function getMovingState() : IMovingState
      {
         return this._movingState;
      }
      
      public function action(param1:String) : void
      {
         var _loc2_:Object = null;
         if(this._avatarProxy.action(param1))
         {
            _loc2_ = {"action":param1};
            dispatchEvent(new DressilyEvent(DressilyEvent.ACTION_BEGIN,_loc2_));
         }
      }
      
      public function currentAction() : String
      {
         if(this._avatarProxy == null)
         {
            return null;
         }
         return this._avatarProxy.currentAction();
      }
      
      public function setAvatar(param1:Object) : void
      {
         var _loc2_:AvatarInfo = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 is String)
         {
            _loc2_ = new AvatarInfo();
            _loc2_.setAvatarInfoWithString(String(param1));
         }
         else
         {
            _loc2_ = AvatarInfo(param1);
         }
         this._avatarProxy.setAvatarInfo(_loc2_);
      }
      
      public function getAvatar() : AvatarInfo
      {
         return this._avatarProxy.getAvatarInfo();
      }
      
      public function setSmoothing() : void
      {
         this._avatarProxy.setSmoothing();
      }
      
      public function dispose() : void
      {
         this.disposeAvatarProxy();
         this._avatarSprite = null;
         this._forbiddenAction = null;
      }
      
      protected function setDefaultAvatar(param1:*) : void
      {
         this._avatarProxy.setAvatarInfo(param1);
      }
      
      protected function getAvatarProxy() : ISceneAvatarProxy
      {
         var _loc1_:IAvatarService = ServiceContainer.instance.getService(IAvatarService);
         return _loc1_.getSceneAvatarProxy(this._forbiddenAction);
      }
      
      private function initAvatarProxy() : void
      {
         this._avatarProxy = this.newAvatarProxy(this._forbiddenAction);
         this._avatarSprite = this._avatarProxy.getSprite();
      }
      
      private function newAvatarProxy(param1:Dictionary = null) : ISceneAvatarProxy
      {
         var _loc2_:ISceneAvatarProxy = this.getAvatarProxy();
         _loc2_.addEventListener(AvatarEvent.AVATAR_SPRITE_COMPLETED,this.onAvatarSpriteCompleted);
         _loc2_.addEventListener(AvatarProxyEvent.onRender,this.onProxyRender);
         return _loc2_;
      }
      
      private function disposeAvatarProxy() : void
      {
         if(this._avatarProxy != null)
         {
            this._avatarProxy.removeEventListener(AvatarEvent.AVATAR_SPRITE_COMPLETED,this.onAvatarSpriteCompleted);
            this._avatarProxy.removeEventListener(AvatarProxyEvent.onRender,this.onProxyRender);
            this._avatarProxy.dispose();
            this._avatarProxy = null;
         }
      }
      
      private function onAvatarSpriteCompleted(param1:AvatarEvent) : void
      {
         if(this._avatarProxy == null)
         {
            return;
         }
         this._avatarProxy.action(this.defaultAction());
         this._avatarSprite = this._avatarProxy.getSprite();
         this.dispatchEvent(new DressilyEvent(DressilyEvent.DRESS_COMPLETED,{}));
      }
      
      private function onProxyRender(param1:Event) : *
      {
         this.dispatchEvent(new DressilyEvent(DressilyEvent.onRender));
      }
      
      private function defaultAction() : String
      {
         var _loc1_:String = this.currentAction();
         if(_loc1_ == "dance")
         {
            return _loc1_;
         }
         if(_loc1_ == null || _loc1_.length < 3)
         {
            _loc1_ = "ddz";
         }
         else
         {
            _loc1_ = _loc1_.substr(0,3);
         }
         return this._movingState.decorateAction(_loc1_);
      }
   }
}

