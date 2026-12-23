// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.substitute
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.callback.CallbackInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.player.dressily.Dressily;
   import mmo.play.player.dressily.DressilyEvent;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   import mmo.play.player.sceneplayer.ScenePlayer;
   
   public class AvatarSubstitute extends Dictionary
   {
      
      private const SubType_Movie__Prefix:String = "m";
      
      private var player:ScenePlayer;
      
      private var playerDressily:IDressily;
      
      private var clothesSymbol:MovieClip;
      
      private var curPriority:int = -1;
      
      private var replaceDressily:IDressily;
      
      private var callbackInfo:CallbackInfo;
      
      private var replaceVers:int = 0;
      
      private var disposed:Boolean = false;
      
      private var isVisiable:Boolean = true;
      
      public function AvatarSubstitute(param1:ScenePlayer)
      {
         super();
         this.player = param1;
         this.playerDressily = this.player.dressily;
         this.playerDressily.addEventListener(DressilyEvent.ACTION_BEGIN,this.onAction);
      }
      
      public function getCurPriority() : int
      {
         return this.curPriority;
      }
      
      private function onAction(param1:DressilyEvent) : void
      {
         if(this.replaceDressily == null)
         {
            return;
         }
         var _loc2_:String = this.player.getMovingState().decorateAction(ActionCodeHelper.DDZN);
         if(ActionCodeHelper.isBaseAction(param1.params.action))
         {
            _loc2_ = param1.params.action;
         }
         this.replaceDressily.action(_loc2_);
      }
      
      public function apply(param1:String, param2:Function = null, param3:* = null, param4:int = 6) : Boolean
      {
         if(param4 < this.curPriority)
         {
            return false;
         }
         if(param2 != null)
         {
            this.callbackInfo = new CallbackInfo(null,param2,param3);
         }
         else
         {
            this.callbackInfo = null;
         }
         this.curPriority = param4;
         ++this.replaceVers;
         if(param1.indexOf(this.SubType_Movie__Prefix) >= 0)
         {
            this.createSkinEffect(param1);
         }
         else
         {
            this.createDressily(param1);
         }
         return true;
      }
      
      public function clear(param1:int = 6) : void
      {
         if(param1 < this.curPriority)
         {
            return;
         }
         this.curPriority = -1;
         ++this.replaceVers;
         if(this.replaceDressily != null)
         {
            this.disposeCurDressily();
            this.player.tempDressily = null;
         }
         if(this.clothesSymbol != null)
         {
            this.playerDressily.avatarSprite.visible = true;
            DisplayUtil.stopAndRemove(this.clothesSymbol);
         }
      }
      
      public function set visible(param1:Boolean) : void
      {
         this.isVisiable = param1;
         if(this.replaceDressily == null)
         {
            return;
         }
         this.replaceDressily.avatarSprite.visible = param1;
         this.playerDressily.avatarSprite.visible = !param1;
      }
      
      private function createSkinEffect(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.substr(1));
         if(this.disposed)
         {
            return;
         }
         if(this.clothesSymbol != null)
         {
            DisplayUtil.stopAndRemove(this.clothesSymbol);
         }
         this.clothesSymbol = new MovieClip();
         this.clothesSymbol.name = this.replaceVers.toString();
         if(this.playerDressily == null)
         {
            this.clothesSymbol.addChild(DisplayUtil.cloneAsBitmap(this.playerDressily.avatarSprite));
         }
         this.loadSkinEffect(_loc2_);
         this.playerDressily.avatarSprite.visible = false;
         var _loc3_:int = this.player.getChildIndex(this.playerDressily.avatarSprite);
         this.player.addChildAt(this.clothesSymbol,_loc3_ + 1);
         if(!this.isVisiable)
         {
            this.visible = false;
         }
         Sprite(this.clothesSymbol).mouseChildren = Sprite(this.playerDressily.avatarSprite).mouseChildren;
         Sprite(this.clothesSymbol).mouseEnabled = Sprite(this.playerDressily.avatarSprite).mouseEnabled;
         if(this.callbackInfo != null)
         {
            this.callbackInfo.apply([null]);
            this.callbackInfo = null;
         }
      }
      
      private function loadSkinEffect(param1:int) : *
      {
         var completeCallback:Function = null;
         var cls:Class = null;
         var res:* = undefined;
         var effectId:int = param1;
         completeCallback = function(param1:MovieClip):void
         {
            while(clothesSymbol.numChildren > 0)
            {
               clothesSymbol.removeChildAt(0);
            }
            clothesSymbol.addChild(param1);
         };
         var clsName:String = "mmo.skineffect.effect" + effectId;
         if(ApplicationDomain.currentDomain.hasDefinition(clsName))
         {
            cls = getDefinitionByName(clsName) as Class;
            res = new cls();
            completeCallback.apply(null,[res]);
         }
         else
         {
            ResScheduler.getResource("skineffect/effect" + effectId,function(param1:*):void
            {
               completeCallback.apply(null,[param1]);
            },clsName);
         }
      }
      
      private function createDressily(param1:String) : void
      {
         var _loc2_:AvatarInfo = new AvatarInfo();
         _loc2_.setAvatarInfoWithString(param1);
         if(this.clothesSymbol != null)
         {
            DisplayUtil.stopAndRemove(this.clothesSymbol);
         }
         var _loc3_:String = this.player.getMovingState().decorateAction(ActionCodeHelper.DDZN);
         var _loc4_:String = this.player.currentAction();
         if(_loc4_ != null && ActionCodeHelper.isBaseAction(_loc4_))
         {
            _loc3_ = _loc4_;
         }
         var _loc5_:IDressily = new Dressily(null,null);
         _loc5_.avatarSprite.name = this.replaceVers.toString();
         _loc5_.action(_loc3_);
         _loc5_.addEventListener(DressilyEvent.DRESS_COMPLETED,this.onDressed);
         _loc5_.setAvatar(_loc2_);
      }
      
      private function onDressed(param1:DressilyEvent) : void
      {
         var _loc2_:Dressily = param1.target as Dressily;
         _loc2_.removeEventListener(DressilyEvent.DRESS_COMPLETED,this.onDressed);
         if(this.disposed || int(_loc2_.avatarSprite.name) != this.replaceVers)
         {
            return;
         }
         if(this.replaceDressily != null)
         {
            this.disposeCurDressily();
         }
         this.replaceDressily = _loc2_;
         this.player.tempDressily = this.replaceDressily;
         this.playerDressily.avatarSprite.visible = false;
         var _loc3_:int = this.player.getChildIndex(this.playerDressily.avatarSprite);
         this.player.addChildAt(_loc2_.avatarSprite,_loc3_ + 1);
         if(!this.isVisiable)
         {
            this.visible = false;
         }
         Sprite(_loc2_.avatarSprite).mouseChildren = Sprite(this.playerDressily.avatarSprite).mouseChildren;
         Sprite(_loc2_.avatarSprite).mouseEnabled = Sprite(this.playerDressily.avatarSprite).mouseEnabled;
         if(this.callbackInfo != null)
         {
            this.callbackInfo.apply([this.replaceDressily]);
            this.callbackInfo = null;
         }
      }
      
      private function disposeCurDressily() : void
      {
         if(this.replaceDressily.avatarSprite.parent != null)
         {
            this.player.removeChild(this.replaceDressily.avatarSprite);
            this.playerDressily.avatarSprite.visible = true;
         }
         this.replaceDressily.dispose();
         this.replaceDressily = null;
      }
      
      public function dispose() : void
      {
         this.disposed = true;
         if(this.replaceDressily != null)
         {
            this.disposeCurDressily();
         }
         this.playerDressily.removeEventListener(DressilyEvent.ACTION_BEGIN,this.onAction);
         if(this.clothesSymbol != null)
         {
            DisplayUtil.stopAndRemove(this.clothesSymbol);
         }
         this.player = null;
         this.playerDressily = null;
         this.callbackInfo = null;
      }
   }
}

