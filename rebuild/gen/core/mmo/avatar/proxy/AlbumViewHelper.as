// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.avatar.AvatarEvent;
   
   public class AlbumViewHelper implements IDispose
   {
      
      private var _avatarProxy:BaseAvatarProxy;
      
      private var _width:int;
      
      private var _height:int;
      
      private var _sprite:Sprite;
      
      public function AlbumViewHelper(param1:BaseAvatarProxy, param2:Sprite, param3:int, param4:int)
      {
         super();
         this._avatarProxy = param1;
         this._sprite = param2;
         this._width = param3;
         this._height = param4;
         this.onAvatarSpriteChanged(null);
         this._avatarProxy.addEventListener(AvatarEvent.AVATAR_SPRITE_CHANGED,this.onAvatarSpriteChanged);
      }
      
      public function dispose() : void
      {
         this._avatarProxy.removeEventListener(AvatarEvent.AVATAR_SPRITE_CHANGED,this.onAvatarSpriteChanged);
         this._avatarProxy = null;
         this._sprite = null;
      }
      
      private function onAvatarSpriteChanged(param1:AvatarEvent) : void
      {
         var _loc2_:Sprite = this._avatarProxy.getSprite();
         if(_loc2_.width / _loc2_.scaleX > this._width || _loc2_.height / _loc2_.scaleY > this._height)
         {
            DisplayUtil.scaleDisplay(this._sprite,this._width,this._height);
         }
      }
   }
}

