// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.AvatarEvent;
   import mmo.interfaces.avatar.IAvatarProxy;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.IClothesService;
   
   public class BaseAvatarProxy extends EventDispatcher implements IAvatarProxy
   {
      
      protected var avatarInfo:AvatarInfo;
      
      protected var avatarSprite:Sprite;
      
      protected var _currentAction:String;
      
      private var _clothesService:IClothesService;
      
      public function BaseAvatarProxy()
      {
         super();
         this.avatarSprite = this.createAvatarContainer();
         this._clothesService = ServiceContainer.instance.getService("ClothesService") as IClothesService;
      }
      
      public function setAvatarInfo(param1:AvatarInfo, param2:Boolean = true) : void
      {
         this.avatarInfo = param1;
         this.onAvatarInfoChanged();
         this.refreshAvatar(param2);
      }
      
      public function getAvatarInfo() : AvatarInfo
      {
         return this.avatarInfo;
      }
      
      public function action(param1:String) : Boolean
      {
         this._currentAction = param1;
         return false;
      }
      
      public function currentAction() : String
      {
         return this._currentAction;
      }
      
      public function get top() : Number
      {
         return this.avatarSprite.height;
      }
      
      public function getSprite() : Sprite
      {
         return this.avatarSprite;
      }
      
      public function dispose() : void
      {
         if(this.avatarSprite == null)
         {
            return;
         }
         this.avatarInfo = null;
         if(this.avatarSprite != null)
         {
            this.avatarSprite = null;
         }
         this._clothesService = null;
      }
      
      protected function createAvatarContainer() : Sprite
      {
         return new Sprite();
      }
      
      protected function onAvatarInfoChanged() : void
      {
         this.dispatchEvent(new AvatarEvent(AvatarEvent.AVATAR_INFO_CHANGED));
      }
      
      protected function onAvatarSpriteChanged(param1:int) : void
      {
         this.dispatchEvent(new AvatarEvent(AvatarEvent.AVATAR_SPRITE_CHANGED,{"clothesId":param1}));
      }
      
      protected function onAvatarSpriteComplete() : void
      {
         this.dispatchEvent(new AvatarEvent(AvatarEvent.AVATAR_SPRITE_COMPLETED));
      }
      
      protected function get clothesService() : IClothesService
      {
         return this._clothesService;
      }
      
      protected function wearClothes(param1:Array, param2:Boolean = true) : void
      {
      }
      
      private function refreshAvatar(param1:Boolean = true) : void
      {
         var _loc2_:Array = this.avatarInfo.getClothes().concat();
         this.wearClothes(_loc2_,param1);
      }
   }
}

