// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.common.utils.tips.TipsType;
   import mmo.interfaces.avatar.AvatarEvent;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.AvatarInfoUtils;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.domain.ApplicationDomainGetter;
   
   public class AlbumAvatarProxy extends BaseAvatarProxy implements IAlbumAvatarProxy
   {
      
      private static const FILE_PATH:String = "skinview/";
      
      private static const EFFECT_FILE_PATH:String = "skinvieweffect/";
      
      private static const PATH_CONFIG:Array = [FILE_PATH,EFFECT_FILE_PATH];
      
      private static const SPRITE_TYPE:String = "_B";
      
      private static const EFFECT_SPRITE_TYPE:String = "_BE";
      
      private static const CONFIG_TYPE:String = "_BINFO";
      
      private var _viewHelper:AlbumViewHelper;
      
      private var _clickable:Boolean;
      
      private var _skins:Array;
      
      private var _avatarContainer:BaseAvatarContainer;
      
      private var _waitLoadingArr:Array;
      
      private var _waitDressUpArr:Array;
      
      private var _domain:ApplicationDomain;
      
      private var _urlAndEventHandlerMap:Object = {};
      
      private var _handContainer:Sprite;
      
      private var _clothesProxys:Vector.<AlbumClothesProxy>;
      
      public function AlbumAvatarProxy(param1:Boolean = false)
      {
         super();
         this._clickable = param1;
         this._skins = [];
         this._waitLoadingArr = [];
         this._waitDressUpArr = [];
         if(this._avatarContainer)
         {
            DisplayUtil.clearContainer(this._avatarContainer);
         }
         this._avatarContainer = new BaseAvatarContainer();
         this._avatarContainer.name = "AvatarCore";
         this.avatarSprite.addChild(this._avatarContainer);
         this._domain = ApplicationDomainGetter.getTempDomain();
         this._urlAndEventHandlerMap = {};
      }
      
      override public function setAvatarInfo(param1:AvatarInfo, param2:Boolean = true) : void
      {
         this.setAvatarInfoWithCustomParts(param1,SkinPosInfo.XIAN_SHI__XING_XIANG_KA,param2);
      }
      
      public function replace(param1:DisplayObject) : Sprite
      {
         var _loc2_:Sprite = this.getSpriteForFixed(param1.width,param1.height);
         if(param1.parent == null)
         {
            return _loc2_;
         }
         param1.parent.addChildAt(_loc2_,param1.parent.getChildIndex(param1));
         DisplayUtil.stopAndRemove(param1);
         return _loc2_;
      }
      
      public function getSpriteForFixed(param1:int, param2:int) : Sprite
      {
         if(this._viewHelper != null)
         {
            this._viewHelper.dispose();
         }
         this._viewHelper = new AlbumViewHelper(this,this._avatarContainer,param1,param2);
         return getSprite();
      }
      
      public function dressUp(param1:Clothes) : void
      {
         var _loc2_:UserClothes = new UserClothes(param1,avatarInfo.getModelType());
         avatarInfo.getClothes().push(_loc2_);
         this.setAvatarInfo(avatarInfo);
      }
      
      public function takeOff(param1:Clothes) : void
      {
         var _loc3_:UserClothes = null;
         var _loc4_:int = 0;
         var _loc2_:Array = avatarInfo.getClothes();
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_.material.id == param1.id)
            {
               _loc4_ = _loc2_.indexOf(_loc3_);
               if(_loc4_ != -1)
               {
                  _loc2_.splice(_loc4_,1);
               }
            }
         }
         this.setAvatarInfo(avatarInfo);
         this.onAvatarSpriteChanged(param1.id);
         onAvatarInfoChanged();
      }
      
      override public function dispose() : void
      {
         var _loc1_:Array = null;
         var _loc2_:UserClothes = null;
         if(this.avatarInfo != null)
         {
            _loc1_ = this.avatarInfo.getClothes().concat();
            for each(_loc2_ in _loc1_)
            {
            }
         }
         if(this._viewHelper != null)
         {
            this._viewHelper.dispose();
            this._viewHelper = null;
         }
         if(this._domain != null)
         {
            this._domain = null;
         }
         this._urlAndEventHandlerMap = null;
         this.disposeSkins();
         super.dispose();
      }
      
      override protected function onAvatarSpriteChanged(param1:int) : void
      {
         super.onAvatarSpriteChanged(param1);
         action("ddzn");
      }
      
      override protected function wearClothes(param1:Array, param2:Boolean = true) : void
      {
         var _loc7_:AlbumClothesProxy = null;
         var _loc8_:UserClothes = null;
         var _loc9_:Clothes = null;
         var _loc10_:AlbumClothesProxy = null;
         var _loc11_:Clothes = null;
         var _loc12_:HashMap = null;
         var _loc13_:int = 0;
         var _loc14_:* = 0;
         var _loc15_:Sprite = null;
         var _loc16_:String = null;
         var _loc3_:Boolean = false;
         var _loc4_:Array = [];
         if(param2)
         {
            _loc4_ = AlbumSuitEffectHelper.filterSuitEffect(param1);
         }
         var _loc5_:Array = [];
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            _loc8_ = UserClothes(param1[_loc6_]);
            _loc9_ = _loc8_.material as Clothes;
            if(_loc9_.hideBodyParts != "")
            {
               _loc5_.push(_loc9_.hideBodyParts);
            }
            this.pushWaitingArr(_loc8_.materialId);
            _loc10_ = new AlbumClothesProxy(_loc8_,this._domain,_loc4_,this.popLoadingArr);
            this._clothesProxys.push(_loc10_);
            _loc6_++;
         }
         for each(var _loc19_ in this._clothesProxys)
         {
            _loc7_ = _loc19_;
            _loc19_;
            _loc11_ = _loc7_.clothes.material as Clothes;
            this.onAvatarSpriteChangedBefore(_loc11_.clothesId);
            _loc12_ = _loc7_.skinList;
            for each(var _loc21_ in _loc12_.getKeys())
            {
               _loc13_ = _loc21_;
               _loc21_;
               if(_loc5_.length > 0)
               {
                  _loc16_ = AvatarHelper.combineList2Str(_loc5_);
                  if(AvatarHelper.checkIsNeedHideClothesParts(_loc16_,_loc13_))
                  {
                     continue;
                  }
               }
               _loc15_ = _loc12_.getValue(_loc13_);
               this._skins[_loc13_] = _loc15_;
               if(this._clickable)
               {
                  this.addClothesTips(_loc11_,_loc15_);
               }
               if(_loc13_ == SkinPosInfo.BEI_JING)
               {
                  if(_loc11_.clothesId < 1513)
                  {
                     _loc15_.scaleX = _loc15_.scaleY = 1.42;
                     _loc15_.y = 38;
                  }
               }
            }
            this.clearContainer(this._avatarContainer);
            _loc14_ = int(this._skins.length - 1);
            while(_loc14_ >= 0)
            {
               if(this._skins[_loc14_] != null)
               {
                  this._avatarContainer.addChild(this._skins[_loc14_]);
               }
               _loc14_--;
            }
            this.popDressUpArr(_loc11_.clothesId);
         }
      }
      
      private function addClothesTips(param1:Clothes, param2:Sprite) : void
      {
         var _loc3_:int = 0;
         var _loc4_:String = null;
         if(String(param1.name).indexOf("_") != 0)
         {
            if(param1.vip)
            {
               _loc3_ = int(TipsType.VIP);
            }
            else
            {
               _loc3_ = int(TipsType.NORMAL);
            }
            _loc4_ = param1.description == null ? "" : param1.description;
            TipsManager.getInstance().addComplexTips(param2,param1.name,_loc4_);
         }
         param2.addEventListener(MouseEvent.CLICK,this.onMouseClickSkin,false,0,true);
      }
      
      private function pushWaitingArr(param1:int) : void
      {
         this._waitLoadingArr.push(param1);
         this._waitDressUpArr.push(param1);
      }
      
      private function popDressUpArr(param1:int) : void
      {
         if(this._waitDressUpArr == null)
         {
            return;
         }
         var _loc2_:int = this._waitDressUpArr.indexOf(param1);
         if(_loc2_ >= 0)
         {
            this._waitDressUpArr.splice(_loc2_,1);
         }
         this.checkClothesComplete(param1);
      }
      
      private function popLoadingArr(param1:int) : void
      {
         if(this._waitLoadingArr == null)
         {
            return;
         }
         var _loc2_:int = this._waitLoadingArr.indexOf(param1);
         if(_loc2_ >= 0)
         {
            this._waitLoadingArr.splice(_loc2_,1);
         }
         this.checkClothesComplete(param1);
      }
      
      private function checkClothesComplete(param1:int) : void
      {
         if(this._waitLoadingArr.indexOf(param1) == -1 && this._waitDressUpArr.indexOf(param1) == -1)
         {
            this.onAvatarSpriteChanged(param1);
            onAvatarInfoChanged();
         }
         if(this._waitLoadingArr.length == 0 && this._waitDressUpArr.length == 0)
         {
            DisplayUtil.play(this._avatarContainer);
            onAvatarSpriteComplete();
         }
      }
      
      private function onAvatarSpriteChangedBefore(param1:int) : void
      {
         this.dispatchEvent(new AvatarEvent(AvatarEvent.AVATAR_SPRITE_CHANGED_BEFORE,{"clothesId":param1}));
      }
      
      public function clearContainer(param1:Sprite) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
         return true;
      }
      
      public function setAvatarInfoWithCustomParts(param1:AvatarInfo, param2:Array, param3:Boolean = true) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.disposeSkins();
         this._skins = [];
         this._waitLoadingArr = [];
         this._clothesProxys = new Vector.<AlbumClothesProxy>();
         var _loc4_:AvatarInfo = AvatarInfoUtils.selectClothesForGivenPart(param1,param2);
         super.setAvatarInfo(_loc4_,param3);
      }
      
      private function onMouseClickSkin(param1:MouseEvent) : void
      {
         var _loc2_:Sprite = param1.currentTarget as Sprite;
         this.dispatchEvent(new AvatarEvent(AvatarEvent.CLOTHES_SELECTED,{"ClothesNo":_loc2_.name}));
      }
      
      public function getClothSkins() : Array
      {
         return this._skins;
      }
      
      private function disposeSkins() : void
      {
         if(this._skins != null)
         {
            this._skins = null;
         }
         this._clothesProxys = null;
         if(this._avatarContainer)
         {
            DisplayUtil.clearContainer(this._avatarContainer);
         }
      }
   }
}

