// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import mmo.avatar.AvatarService;
   import mmo.avatar.cache.ClothBitmap;
   import mmo.avatar.cache.ClothPartBitmap;
   import mmo.avatar.cache.ClothesCacher;
   import mmo.avatar.cache.FrameData;
   import mmo.avatar.skin.SkinProxy;
   import mmo.avatar.skin.SkinProxyContainer;
   import mmo.avatar.skin.SkinProxyEvent;
   import mmo.avatar.skin.SkinProxyFrameData;
   import mmo.common.DisplayUtil;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.frameparallel.FrameParallelManager;
   import mmo.interfaces.avatar.AvatarProxyEvent;
   import mmo.interfaces.avatar.ISceneAvatarProxy;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.AvatarInfoUtils;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class SceneAvatarProxy extends BaseAvatarProxy implements ISceneAvatarProxy
   {
      
      private static var frameParallelManager:FrameParallelManager;
      
      private static const MaxParallel:int = 4;
      
      private var _waitingClothList:Array;
      
      private var _waitingVersion:int;
      
      protected var skinProxies:Vector.<SkinProxy>;
      
      protected var clothList:Array = [];
      
      protected var _forbiddenAction:Dictionary;
      
      private var _wearClothesVersion:int = 0;
      
      private var _lastWearVersion:int = 0;
      
      private var _isDisposed:Boolean = false;
      
      private var _top:Number = 0;
      
      private var _prevTopActoin:String;
      
      private var bitmap:Bitmap;
      
      private var bitmapData:BitmapData;
      
      private var _hasFrameEvent:Boolean = false;
      
      private var mergeBitmapDataMap:Object = {};
      
      private var _isSpecialAction:Boolean = false;
      
      private var _waitingAvatarInfo:AvatarInfo;
      
      private var _moveType:String;
      
      public function SceneAvatarProxy(param1:Dictionary = null)
      {
         super();
         this._forbiddenAction = param1;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onSceneDisposed);
         if(frameParallelManager == null)
         {
            frameParallelManager = new FrameParallelManager(this.maxParallel);
         }
         if(AvatarService.mergeAvatar)
         {
            this.bitmap = new Bitmap();
            this.bitmap.name = "avatarBitmap";
            this.avatarSprite.addChild(this.bitmap);
            this.avatarSprite.name = "avatarSprite";
            this.addFrameEvent();
         }
      }
      
      protected function get maxParallel() : int
      {
         return MaxParallel;
      }
      
      override public function get top() : Number
      {
         return this._top;
      }
      
      public function setMoveType(param1:String) : void
      {
         this._moveType = param1;
      }
      
      public function getMoveType() : String
      {
         return this._moveType;
      }
      
      public function setSmoothing() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:SkinProxy = null;
         if(this.skinProxies != null)
         {
            _loc1_ = 0;
            _loc2_ = int(this.skinProxies.length);
            while(_loc1_ < _loc2_)
            {
               _loc3_ = this.skinProxies[_loc1_];
               if(_loc3_ != null)
               {
                  _loc3_.setSmoothing();
               }
               _loc1_++;
            }
         }
      }
      
      override public function action(param1:String) : Boolean
      {
         var _loc4_:SkinProxy = null;
         this._currentAction = param1;
         if(this.skinProxies == null)
         {
            return false;
         }
         this._isSpecialAction = false;
         var _loc2_:int = 0;
         var _loc3_:int = int(this.skinProxies.length);
         while(_loc2_ < _loc3_)
         {
            _loc4_ = this.skinProxies[_loc2_];
            if(_loc4_ != null)
            {
               this._isSpecialAction = _loc4_.action(param1) || this._isSpecialAction;
            }
            _loc2_++;
         }
         if(AvatarService.mergeAvatar)
         {
            if(this._isSpecialAction && this.bitmap.parent != null)
            {
               this.avatarSprite.removeChild(this.bitmap);
            }
            else if(this.bitmap.parent == null)
            {
               this.avatarSprite.addChild(this.bitmap);
            }
         }
         return true;
      }
      
      override public function setAvatarInfo(param1:AvatarInfo, param2:Boolean = true) : void
      {
         if(param1 == null || this._isDisposed)
         {
            return;
         }
         var _loc3_:AvatarInfo = AvatarInfoUtils.selectClothesForGivenPart(param1,SkinPosInfo.XIAN_SHI__CHANG_JING);
         if(this.skinProxyContainer.isSuspend)
         {
            this._waitingAvatarInfo = _loc3_;
            this.addFrameEvent();
         }
         else
         {
            super.setAvatarInfo(_loc3_,param2);
         }
      }
      
      override public function dispose() : void
      {
         if(this._isDisposed)
         {
            return;
         }
         this._isDisposed = true;
         SkinProxyContainer(this.avatarSprite).dispose();
         this.removeFrameEvent();
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onSceneDisposed);
         this.disposeProxies();
         this.releaseClothes(this.clothList);
         this.clothList = null;
         if(this._waitingClothList != null)
         {
            this.releaseClothes(this._waitingClothList);
            this._waitingClothList = null;
         }
         this._forbiddenAction = null;
         if(this.bitmapData != null)
         {
            this.bitmapData.dispose();
         }
         DisplayUtil.stopAndRemove(this.bitmap);
         this.bitmap = null;
         super.dispose();
      }
      
      private function releaseClothes(param1:Array) : void
      {
         ClothesCacher.instance.releaseClothes(param1);
      }
      
      override protected function createAvatarContainer() : Sprite
      {
         return new SkinProxyContainer();
      }
      
      override protected function onAvatarSpriteChanged(param1:int) : void
      {
         super.onAvatarSpriteChanged(param1);
      }
      
      override protected function wearClothes(param1:Array, param2:Boolean = true) : void
      {
         ++this._wearClothesVersion;
         ClothesCacher.instance.cacheUserClothes(param1,this.onCahcedClothes,this,this._wearClothesVersion);
      }
      
      private function get skinProxyContainer() : SkinProxyContainer
      {
         return this.avatarSprite as SkinProxyContainer;
      }
      
      private function onSceneDisposed(param1:SceneManagerEvent) : void
      {
         this.dispose();
      }
      
      private function onCahcedClothes(param1:Array, param2:int) : void
      {
         var _loc4_:Clothes = null;
         if(this._isDisposed || this._isSpecialAction)
         {
            return;
         }
         var _loc3_:Boolean = false;
         if(param1.length == 1 && this._lastWearVersion == 0)
         {
            _loc4_ = param1[0];
            if(AvatarService.defaultClothIds.indexOf(_loc4_.clothesId) != -1)
            {
               _loc3_ = true;
            }
         }
         if(!SceneManager.getInstance().isSuspend && (Boolean(frameParallelManager.executable()) || _loc3_))
         {
            this.wearSkins(param1,param2,_loc3_);
         }
         else
         {
            if(this._waitingClothList != null)
            {
               this.releaseClothes(this._waitingClothList);
            }
            this._waitingClothList = param1;
            this._waitingVersion = param2;
            this.addFrameEvent();
         }
      }
      
      private function addFrameEvent() : void
      {
         if(this._hasFrameEvent)
         {
            return;
         }
         this._hasFrameEvent = true;
         EnterFrameManager.instance.registerFun(this.onFrame,null,1);
      }
      
      private function removeFrameEvent() : void
      {
         if(AvatarService.mergeAvatar)
         {
            return;
         }
         this._hasFrameEvent = false;
         EnterFrameManager.instance.removeFun(this.onFrame);
      }
      
      private function onFrame() : void
      {
         if(this._isDisposed || Boolean(SceneManager.getInstance().isSuspend) || this.skinProxyContainer.isSuspend)
         {
            return;
         }
         if(this._waitingAvatarInfo != null)
         {
            super.setAvatarInfo(this._waitingAvatarInfo);
            this._waitingAvatarInfo = null;
            return;
         }
         if(this._waitingClothList != null && Boolean(frameParallelManager.executable()))
         {
            this.wearSkins(this._waitingClothList,this._waitingVersion,false);
            this._waitingClothList = null;
            this._waitingVersion = 0;
            this.removeFrameEvent();
         }
         if(AvatarService.mergeAvatar)
         {
            this.refreshSkinProxies();
         }
      }
      
      private function refreshSkinProxies() : void
      {
         var _loc4_:SkinProxyFrameData = null;
         var _loc5_:FrameData = null;
         var _loc6_:SkinProxy = null;
         var _loc7_:int = 0;
         var _loc10_:Rectangle = null;
         var _loc11_:Point = null;
         if(SceneManager.getInstance().isSuspend)
         {
            return;
         }
         if(this.skinProxies == null)
         {
            return;
         }
         var _loc1_:String = "";
         var _loc2_:Vector.<FrameData> = new Vector.<FrameData>();
         var _loc3_:Rectangle = new Rectangle();
         var _loc8_:* = int(this.skinProxies.length - 1);
         while(_loc8_ >= 0)
         {
            _loc6_ = this.skinProxies[_loc8_];
            if(_loc6_ != null)
            {
               _loc4_ = _loc6_.getFrameData();
               _loc5_ = _loc4_.frameData;
               if(!(_loc5_ == null || _loc5_.bitmapData == null))
               {
                  _loc2_.push(_loc5_);
                  _loc3_ = _loc3_.union(_loc5_.rect);
                  _loc1_ += _loc5_.index + ",";
                  _loc7_ = _loc4_.scaleX;
               }
            }
            _loc8_--;
         }
         if(_loc3_.width == 0 || _loc3_.height == 0)
         {
            this.bitmap.bitmapData = null;
            return;
         }
         var _loc9_:Rectangle = _loc3_.clone();
         if(_loc7_ == -1)
         {
            _loc9_.x = -_loc9_.x;
         }
         this.bitmapData = this.mergeBitmapDataMap[_loc1_];
         if(this.bitmapData != null)
         {
            this.setBitmapData(this.bitmapData,_loc9_,_loc7_);
            return;
         }
         this.bitmapData = new BitmapData(_loc3_.width,_loc3_.height,true,0);
         for each(_loc5_ in _loc2_)
         {
            _loc10_ = _loc5_.bitmapData.rect;
            _loc11_ = new Point(_loc5_.rect.x - _loc3_.x,_loc5_.rect.y - _loc3_.y);
            this.bitmapData.copyPixels(_loc5_.bitmapData,_loc10_,_loc11_,null,null,true);
         }
         this.setBitmapData(this.bitmapData,_loc9_,_loc7_);
         this.mergeBitmapDataMap[_loc1_] = this.bitmapData;
      }
      
      private function setBitmapData(param1:BitmapData, param2:Rectangle, param3:int) : void
      {
         if(this.bitmap.bitmapData != this.bitmapData)
         {
            this.bitmap.bitmapData = this.bitmapData;
         }
         if(this.bitmap.x != param2.x)
         {
            this.bitmap.x = param2.x;
         }
         if(this.bitmap.y != param2.y)
         {
            this.bitmap.y = param2.y;
         }
         if(this.bitmap.scaleX != param3)
         {
            this.bitmap.scaleX = param3;
         }
      }
      
      private function wearSkins(param1:Array, param2:int, param3:Boolean) : void
      {
         if(!param3 && param2 < this._lastWearVersion)
         {
            return;
         }
         this.releaseClothes(this.clothList);
         this.clothList = param1;
         this._lastWearVersion = param2;
         this.disposeProxies();
         this.createSkinProxies();
         this.showSkins();
         this.action(this._currentAction);
         onAvatarSpriteComplete();
         this.bitmapData = null;
      }
      
      private function createSkinProxies() : void
      {
         var _loc1_:Clothes = null;
         var _loc4_:ClothBitmap = null;
         var _loc5_:ClothesParts = null;
         var _loc6_:ClothPartBitmap = null;
         var _loc7_:SkinProxy = null;
         var _loc8_:int = 0;
         var _loc9_:String = null;
         if(this._isDisposed)
         {
            return;
         }
         this.skinProxies = new Vector.<SkinProxy>(SkinPosInfo.TOTAL,true);
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < this.clothList.length)
         {
            _loc1_ = this.clothList[_loc3_] as Clothes;
            if(_loc1_.hideBodyParts != "")
            {
               _loc2_.push(_loc1_.hideBodyParts);
            }
            _loc3_++;
         }
         for each(_loc1_ in this.clothList)
         {
            _loc4_ = ClothesCacher.instance.getClothCache(_loc1_.clothesId);
            for each(_loc5_ in _loc1_.parts)
            {
               if(_loc2_.length > 0)
               {
                  _loc9_ = AvatarHelper.combineList2Str(_loc2_);
                  if(AvatarHelper.checkIsNeedHideClothesParts(_loc9_,_loc5_.clothesPos))
                  {
                     continue;
                  }
               }
               _loc6_ = _loc4_.getPart(_loc5_.clothesNo);
               if(_loc6_ != null)
               {
                  _loc7_ = new SkinProxy(this.avatarSprite,_loc5_,_loc6_,this._forbiddenAction);
                  _loc8_ = int(_loc7_.clothesPartsData.clothesPos);
                  this.skinProxies[_loc8_] = _loc7_;
               }
            }
         }
      }
      
      private function showSkins() : void
      {
         var _loc2_:Clothes = null;
         var _loc3_:SkinProxy = null;
         var _loc1_:* = int(this.skinProxies.length - 1);
         while(_loc1_ >= 0)
         {
            _loc3_ = this.skinProxies[_loc1_] as SkinProxy;
            if(_loc3_ != null)
            {
               _loc3_.addEventListener(SkinProxyEvent.onRender,this.onProxyRender);
               if(!AvatarService.mergeAvatar)
               {
                  this.avatarSprite.addChild(_loc3_.displayObject);
               }
            }
            _loc1_--;
         }
         for each(_loc2_ in this.clothList)
         {
            this.onAvatarSpriteChanged(_loc2_.clothesId);
         }
      }
      
      private function onProxyRender(param1:SkinProxyEvent) : void
      {
         if(param1.action != this._prevTopActoin)
         {
            this._top = param1.top;
            this._prevTopActoin = param1.action;
         }
         else if(param1.top < this._top)
         {
            this._top = param1.top;
         }
         this.dispatchEvent(new AvatarProxyEvent(AvatarProxyEvent.onRender,this));
      }
      
      private function disposeProxies() : void
      {
         var _loc3_:SkinProxy = null;
         if(this.skinProxies == null)
         {
            return;
         }
         var _loc1_:int = 0;
         var _loc2_:int = int(this.skinProxies.length);
         while(_loc1_ < _loc2_)
         {
            _loc3_ = this.skinProxies[_loc1_] as SkinProxy;
            if(_loc3_ != null)
            {
               _loc3_.removeEventListener(SkinProxyEvent.onRender,this.onProxyRender);
               _loc3_.dispose();
            }
            _loc1_++;
         }
         this.skinProxies = null;
      }
      
      private function clearSkin() : void
      {
         var _loc1_:Sprite = null;
         try
         {
            _loc1_ = this.avatarSprite;
            while(_loc1_.numChildren > 0)
            {
               _loc1_.removeChildAt(0);
            }
         }
         catch(e:Error)
         {
         }
      }
   }
}

