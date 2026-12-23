// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer
{
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.PixelSnapping;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.common.DisplayUtil;
   import mmo.common.member.MemberManager;
   import mmo.common.words.BadWordsFilter;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.play.player.dressily.DressilyEvent;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.mstate.IMovingState;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.talkable.ITalkable;
   import mmo.play.scene.helper.player.SelectedSymbolHelper;
   import mmo.play.scene.helper.player.ShadowSymbolHelper;
   
   public class Player extends PlayerBase implements IMovable, IDressily, ITalkable
   {
      
      private var _dressily:IDressily;
      
      private var _talkable:ITalkable;
      
      private var childContainer:Sprite;
      
      private var _nicknameSprite:Sprite;
      
      private var _txtNickName:TextField;
      
      private var _nickNameBitmap:Bitmap;
      
      private var _nickNameBitmapBack:Bitmap;
      
      private var _isUseNickNameCard:Boolean;
      
      private var _titleBitmap:Bitmap;
      
      private var _iconSprite:Sprite;
      
      private var _familyBitmap:Bitmap;
      
      private var _fixIconSprite:Sprite;
      
      private var _iconMap:Object = {};
      
      private var _fixIconMap:Object = {};
      
      private var _prevAvatarTop:Number = -100;
      
      private var _needShadow:Boolean = true;
      
      private var _avatarGlow:Boolean = true;
      
      private var _selectedSymbolContainer:Bitmap;
      
      private var _shadowSymbolContainer:Bitmap;
      
      private var _flipV:Boolean = false;
      
      private var _flipH:Boolean = false;
      
      private var _preFlipH:Boolean = false;
      
      private var _smoothing:Boolean = false;
      
      private var _namePosition:Point = new Point();
      
      public function Player(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1);
         this.initNickNameText();
         this.initTitlePanel();
         this.initIconSprite();
         this.initFamilySprite();
         this._needShadow = param2;
         this._avatarGlow = false;
      }
      
      private static function getBoundsX(param1:DisplayObject, param2:DisplayObject = null) : Rectangle
      {
         if(param2 == null)
         {
            param2 = param1;
         }
         var _loc3_:DisplayObject = null;
         if(param1 is DisplayObjectContainer)
         {
            _loc3_ = DisplayObjectContainer(param1).getChildByName("bounds");
         }
         if(_loc3_ == null)
         {
            return param1.getBounds(param2);
         }
         return _loc3_.getBounds(param2);
      }
      
      private static function getBoundsCX(param1:DisplayObjectContainer) : Rectangle
      {
         var _loc4_:DisplayObject = null;
         var _loc2_:Rectangle = new Rectangle();
         var _loc3_:int = 0;
         while(_loc3_ < param1.numChildren)
         {
            _loc4_ = param1.getChildAt(_loc3_);
            if(_loc4_ != null)
            {
               _loc2_ = _loc2_.union(getBoundsX(_loc4_,param1));
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function initNickNameText() : void
      {
         this._txtNickName = new TextField();
         this._txtNickName.name = "txtNickname";
         this._txtNickName.selectable = false;
         this._txtNickName.autoSize = TextFieldAutoSize.CENTER;
         this._txtNickName.y = 10;
         this._txtNickName.text = "";
         var _loc1_:TextFormat = new TextFormat("宋体",12);
         _loc1_.align = TextFormatAlign.CENTER;
         this._txtNickName.setTextFormat(_loc1_);
         this._nicknameSprite = new Sprite();
         this._nicknameSprite.name = "_nicknameSprite";
         this._nicknameSprite.addChild(this._txtNickName);
         this._nickNameBitmap = new Bitmap();
         this._nickNameBitmap.name = "nickNameBitmap";
      }
      
      private function initTitlePanel() : void
      {
         this._titleBitmap = new Bitmap(null,PixelSnapping.ALWAYS,true);
         this._titleBitmap.name = "titleBitmap";
      }
      
      private function initFamilySprite() : void
      {
         this._familyBitmap = new Bitmap(null,PixelSnapping.ALWAYS,true);
         this._familyBitmap.name = "familyBitmap";
      }
      
      private function initIconSprite() : void
      {
         this._iconSprite = new Sprite();
         this._iconSprite.name = "_iconSprite";
         this._fixIconSprite = new Sprite();
         this._fixIconSprite.name = "_fixIconSprite";
         DisplayUtil.setMouseEnabled(this._iconSprite,true,true);
         DisplayUtil.setMouseEnabled(this._fixIconSprite,true,true);
      }
      
      public function initMemberFormat(param1:Boolean = true) : void
      {
         var isAddIcon:Boolean = param1;
         MemberManager.addMemberIcon(this._txtNickName,function(param1:DisplayObject):void
         {
            _namePosition.x = _txtNickName.x;
            _namePosition.y = _txtNickName.y;
            setNickNameBitmap(param1);
         },isAddIcon);
         this.resetTopSprites(true);
      }
      
      public function get top() : Number
      {
         return this._dressily.top;
      }
      
      final public function get nameSprite() : DisplayObject
      {
         return this._nickNameBitmap;
      }
      
      public function get avatarGlow() : Boolean
      {
         return this._avatarGlow;
      }
      
      public function get isUseNickNameCard() : Boolean
      {
         return this._isUseNickNameCard;
      }
      
      public function get namePosition() : Point
      {
         return this._namePosition;
      }
      
      public function setFlip() : void
      {
         this._flipV = true;
      }
      
      public function get flipV() : Boolean
      {
         return this._flipV;
      }
      
      public function get flipH() : Boolean
      {
         return this._flipH;
      }
      
      public function set flipH(param1:Boolean) : void
      {
         this._flipH = param1;
         this.resetTopSprites(true);
      }
      
      public function setNickName(param1:String) : void
      {
         this._txtNickName.text = BadWordsFilter.maskBannedWords(param1);
         if(this._isUseNickNameCard)
         {
            return;
         }
         this._namePosition.x = this._txtNickName.x;
         this._namePosition.y = this._txtNickName.y;
         this.setNickNameBitmap(this._nicknameSprite);
      }
      
      public function setNickNameCard(param1:Sprite) : void
      {
         this._namePosition.x = param1["nick"].x;
         this._namePosition.y = param1["nick"].y;
         this._isUseNickNameCard = true;
         this.setNickNameBitmap(param1);
      }
      
      public function removeNickNameCard() : void
      {
         this._namePosition.x = this._txtNickName.x;
         this._namePosition.y = this._txtNickName.y;
         this._isUseNickNameCard = false;
         this.setNickNameBitmap(this._nicknameSprite);
      }
      
      public function setTitle(param1:DisplayObject) : void
      {
         this.setBitmapSprite(this._titleBitmap,param1);
      }
      
      public function setFamilySprite(param1:DisplayObject) : void
      {
         this.setBitmapSprite(this._familyBitmap,param1);
      }
      
      private function setBitmapSprite(param1:Bitmap, param2:DisplayObject) : void
      {
         var _loc3_:Bitmap = null;
         if(param1.bitmapData != null)
         {
            param1.bitmapData.dispose();
         }
         if(param2 == null)
         {
            param1.bitmapData = null;
            if(param1.parent != null)
            {
               this.removeChild(param1);
            }
         }
         else
         {
            _loc3_ = DisplayUtil.cloneAsBitmap(param2);
            param1.bitmapData = _loc3_.bitmapData;
            param1.x = -param1.width / 2;
            this.resetTopSprites(true);
         }
      }
      
      internal function resetTopSprites(param1:Boolean = false, param2:Number = NaN) : void
      {
         if(isNaN(param2))
         {
            if(this.dressily == null)
            {
               return;
            }
            param2 = this.dressily.top;
         }
         if(Math.abs(param2 - this._prevAvatarTop) < 15 && !param1)
         {
            return;
         }
         if(this._nickNameBitmap.bitmapData == null)
         {
            return;
         }
         this._prevAvatarTop = param2;
         var _loc3_:Number = param2 - this._titleBitmap.height + 3;
         this._titleBitmap.y = _loc3_;
         _loc3_ -= 20;
         this._familyBitmap.y = _loc3_;
         if(this._flipV)
         {
            this._nickNameBitmap.y = 20 + this._nickNameBitmap.height;
            this._titleBitmap.y += this._titleBitmap.height;
            this._nickNameBitmap.scaleY = -1;
            this._titleBitmap.scaleY = -1;
         }
         if(this._flipH != this._preFlipH)
         {
            this.setFlipHorizontalParams(this._nickNameBitmap,this._flipH);
            this.setFlipHorizontalParams(this._titleBitmap,this._flipH);
            this.setFlipHorizontalParams(this._familyBitmap,this._flipH);
            this.setFlipHorizontalParams(this._fixIconSprite,this._flipH);
            this._iconSprite.scaleX = this._flipH ? -1 : 1;
            this._fixIconSprite.scaleX = this._flipH ? -1 : 1;
            this._preFlipH = this._flipH;
         }
         if(this._fixIconSprite.numChildren > 0)
         {
            _loc3_ = this.getFixXBottomY(this._fixIconSprite);
            this._fixIconSprite.y = _loc3_;
         }
         if(this._iconSprite.numChildren > 0)
         {
            if(this._fixIconSprite.numChildren > 0)
            {
               _loc3_ = this.getFixYBottomY(this._fixIconSprite);
            }
            _loc3_ += this.getFixYBottomY(this._iconSprite);
            this._iconSprite.y = _loc3_;
         }
         if(this._nickNameBitmap.parent == null)
         {
            this.addChild(this._nickNameBitmap);
         }
         if(this._titleBitmap.parent == null)
         {
            this.addChild(this._titleBitmap);
         }
         if(this._familyBitmap.parent == null)
         {
            this.addChild(this._familyBitmap);
         }
         if(this._fixIconSprite.numChildren == 0)
         {
            if(this._fixIconSprite.parent != null)
            {
               this.removeChild(this._fixIconSprite);
            }
         }
         else if(this._fixIconSprite.parent == null)
         {
            this.addChild(this._fixIconSprite);
         }
         if(this._iconSprite.numChildren == 0)
         {
            if(this._iconSprite.parent != null)
            {
               this.removeChild(this._iconSprite);
            }
         }
         else if(this._iconSprite.parent == null)
         {
            this.addChild(this._iconSprite);
         }
      }
      
      private function setFlipHorizontalParams(param1:DisplayObject, param2:Boolean) : *
      {
         if(param2)
         {
            param1.scaleX = -1;
            param1.x = param1.width / 2;
         }
         else
         {
            param1.scaleX = 1;
            param1.x = -param1.width / 2;
         }
      }
      
      public function addTopIcon(param1:String, param2:DisplayObject) : void
      {
         var _loc3_:DisplayObject = null;
         if(this._iconMap == null)
         {
            this._iconMap = {};
         }
         if(this._iconMap.hasOwnProperty(param1))
         {
            _loc3_ = this._iconMap[param1] as DisplayObject;
            if(_loc3_.parent != null)
            {
               _loc3_.parent.removeChild(_loc3_);
            }
         }
         this._iconMap[param1] = param2;
         this.showIcons();
      }
      
      private function getFixXBottomY(param1:Sprite) : Number
      {
         var _loc2_:Rectangle = getBoundsCX(param1);
         if(this._flipV)
         {
            return this._titleBitmap.y - this._titleBitmap.height - _loc2_.bottom;
         }
         return this._titleBitmap.y - _loc2_.bottom;
      }
      
      private function getFixYBottomY(param1:Sprite) : Number
      {
         var _loc2_:Rectangle = getBoundsCX(param1);
         if(this._flipV)
         {
            return this._fixIconSprite.y - this._fixIconSprite.height - _loc2_.bottom;
         }
         return this._fixIconSprite.y - _loc2_.bottom;
      }
      
      public function removeTopIcon(param1:String) : *
      {
         var _loc2_:DisplayObject = null;
         if(this._iconMap == null)
         {
            return;
         }
         for each(_loc2_ in this._iconMap)
         {
            if(_loc2_ != null)
            {
               DisplayUtil.stopAndRemove(_loc2_);
            }
         }
         delete this._iconMap[param1];
         this.showIcons();
      }
      
      public function addFixTopIcon(param1:String, param2:DisplayObject) : void
      {
         var _loc3_:DisplayObject = null;
         if(this._fixIconMap.hasOwnProperty(param1))
         {
            _loc3_ = this._fixIconMap[param1] as DisplayObject;
            DisplayUtil.stopAndRemove(_loc3_);
         }
         this._fixIconMap[param1] = param2;
         this.showIcons();
      }
      
      public function removeFixTopIcon(param1:String) : *
      {
         var _loc2_:DisplayObject = null;
         for each(_loc2_ in this._fixIconMap)
         {
            if(_loc2_ != null)
            {
               DisplayUtil.stopAndRemove(_loc2_);
            }
         }
         delete this._fixIconMap[param1];
         this.showIcons();
      }
      
      public function get fixIconSprite() : Sprite
      {
         return this._fixIconSprite;
      }
      
      public function get iconSprite() : Sprite
      {
         return this._iconSprite;
      }
      
      private function showIcons() : void
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:Rectangle = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:Rectangle = null;
         var _loc1_:DisplayObject = null;
         var _loc2_:DisplayObject = null;
         for each(_loc3_ in this._fixIconMap)
         {
            this._fixIconSprite.addChild(_loc3_);
            _loc3_.x = -_loc3_.width / 2;
            if(_loc2_ == null)
            {
               _loc3_.y = 0;
            }
            else
            {
               _loc3_.y = _loc2_.y - _loc2_.height - 2;
            }
            _loc2_ = _loc3_;
         }
         _loc4_ = null;
         for each(_loc5_ in this._iconMap)
         {
            _loc6_ = getBoundsX(_loc5_);
            this._iconSprite.addChild(_loc5_);
            _loc5_.x = -(_loc6_.left + _loc6_.right) / 2;
            if(_loc4_ == null)
            {
               _loc5_.y = 0;
            }
            else
            {
               _loc5_.y = _loc4_.y - 2 - _loc4_.height;
            }
            _loc4_ = _loc6_;
         }
         this.resetTopSprites(true);
      }
      
      final public function setDressily(param1:IDressily) : void
      {
         this._dressily = param1;
         this._dressily.addEventListener(DressilyEvent.DRESS_COMPLETED,this.onDress_Completed);
         this._dressily.addEventListener(DressilyEvent.onRender,this.onDressilyRender);
         if(this._needShadow)
         {
            this.addShadow();
         }
         if(this._avatarGlow)
         {
            DisplayUtil.applyAvatarGlow(this._dressily.avatarSprite);
         }
      }
      
      final public function get dressily() : IDressily
      {
         return this._dressily;
      }
      
      final public function setTalkable(param1:ITalkable) : void
      {
         this._talkable = param1;
      }
      
      final public function get avatarSprite() : DisplayObject
      {
         return this._dressily.avatarSprite;
      }
      
      public function get selfSymbol() : Bitmap
      {
         return this._selectedSymbolContainer;
      }
      
      public function get shadowSymbol() : Bitmap
      {
         return this._shadowSymbolContainer;
      }
      
      final public function setMovingState(param1:IMovingState, param2:Boolean = true) : void
      {
         this._dressily.setMovingState(param1,param2);
      }
      
      final public function getMovingState() : IMovingState
      {
         return this._dressily.getMovingState();
      }
      
      final public function action(param1:String) : void
      {
         if(this._dressily == null)
         {
            return;
         }
         this._dressily.action(param1);
      }
      
      final public function currentAction() : String
      {
         if(this.isDisposed)
         {
            return "ddzn";
         }
         return this._dressily.currentAction();
      }
      
      final public function setAvatar(param1:Object) : void
      {
         if(this._dressily == null)
         {
            return;
         }
         this._dressily.setAvatar(param1);
         if(this.currentAction() == "dance")
         {
            this.action("ddzn");
         }
      }
      
      final public function getAvatar() : AvatarInfo
      {
         return this._dressily.getAvatar();
      }
      
      final public function setSmoothing() : void
      {
         this._smoothing = true;
         this._dressily.setSmoothing();
         this._nickNameBitmap.smoothing = true;
         this._titleBitmap.smoothing = true;
      }
      
      final public function addSelfSymbol() : void
      {
         if(this._selectedSymbolContainer != null)
         {
            this._selectedSymbolContainer.visible = true;
            return;
         }
         this._selectedSymbolContainer = new Bitmap();
         this.addChildAt(this._selectedSymbolContainer,0);
         SelectedSymbolHelper.addSelectedSymbol(this._selectedSymbolContainer);
      }
      
      public function removeSelfSymbol() : void
      {
         if(this._selectedSymbolContainer != null)
         {
            this._selectedSymbolContainer.visible = false;
         }
      }
      
      final public function addShadow() : void
      {
         if(this._shadowSymbolContainer != null)
         {
            return;
         }
         this._shadowSymbolContainer = new Bitmap();
         this._shadowSymbolContainer.name = "mc_shadow";
         this.addChildAt(this._shadowSymbolContainer,0);
         ShadowSymbolHelper.addSelectedSymbol(this._shadowSymbolContainer);
      }
      
      final public function applyGlow() : void
      {
         DisplayUtil.applyAvatarGlow(this._dressily.avatarSprite);
      }
      
      final public function say(param1:String, param2:Boolean = false) : void
      {
         this._talkable.say(param1,param2);
      }
      
      final public function smile(param1:int) : void
      {
         this._talkable.smile(param1);
      }
      
      override public function set isFreelyMove(param1:Boolean) : void
      {
         if(param1 == super.isFreelyMove)
         {
            return;
         }
         super.isFreelyMove = param1;
         if(this._shadowSymbolContainer == null)
         {
            return;
         }
      }
      
      private function disposeBm(param1:Bitmap) : void
      {
         if(param1.bitmapData != null)
         {
            param1.bitmapData.dispose();
         }
         DisplayUtil.stopAndRemove(param1);
         param1 = null;
      }
      
      override public function dispose() : void
      {
         this._nicknameSprite = null;
         this._iconSprite = null;
         this._iconMap = null;
         this.disposeBm(this._nickNameBitmap);
         this.disposeBm(this._familyBitmap);
         this.disposeBm(this._titleBitmap);
         if(this._talkable != null)
         {
            this._talkable.dispose();
            this._talkable = null;
         }
         if(this._dressily != null)
         {
            this._dressily.removeEventListener(DressilyEvent.DRESS_COMPLETED,this.onDress_Completed);
            this._dressily.removeEventListener(DressilyEvent.onRender,this.onDressilyRender);
            this._dressily.dispose();
            this._dressily = null;
         }
         super.dispose();
         DisplayUtil.stopAndRemove(this);
      }
      
      override protected function addListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         super.addListener(param1,param2,param3,param4,param5);
         if(this._dressily != null)
         {
            this._dressily.addEventListener(param1,param2,param3,param4,param5);
         }
      }
      
      override protected function removeListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         super.removeListener(param1,param2,param3);
         if(this._dressily != null)
         {
            this._dressily.removeEventListener(param1,param2,param3);
         }
      }
      
      protected function onDressCompleted() : void
      {
      }
      
      protected function onRender() : void
      {
      }
      
      private function onDress_Completed(param1:DressilyEvent) : void
      {
         this.onDressCompleted();
         if(this._iconSprite.parent == null)
         {
            this.addChild(this._iconSprite);
         }
         this.resetTopSprites();
      }
      
      private function onDressilyRender(param1:Event) : void
      {
         this.resetTopSprites();
         this.onRender();
      }
      
      private function setNickNameBitmap(param1:DisplayObject) : *
      {
         if(this.isDisposed)
         {
            return;
         }
         if(this._nickNameBitmap.bitmapData != null)
         {
            this._nickNameBitmap.bitmapData.dispose();
         }
         var _loc2_:Bitmap = DisplayUtil.cloneAsBitmap(param1);
         if(_loc2_ == null)
         {
            this._nickNameBitmap.bitmapData = null;
            return;
         }
         var _loc3_:Rectangle = param1.getBounds(param1);
         var _loc4_:Number = _loc3_.x - this._namePosition.x;
         var _loc5_:Number = _loc3_.y - this._namePosition.y;
         this._nickNameBitmap.bitmapData = _loc2_.bitmapData;
         this._nickNameBitmap.x = -this._nickNameBitmap.width / 2;
         this._nickNameBitmap.y = 10;
         this._namePosition.x = this._nickNameBitmap.x - _loc4_;
         this._namePosition.y = this._nickNameBitmap.y - _loc5_;
         this.resetTopSprites(true);
      }
   }
}

