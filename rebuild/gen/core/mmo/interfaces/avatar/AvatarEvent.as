// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.events.Event;
   
   public class AvatarEvent extends Event
   {
      
      public static const AVATAR_INFO_CHANGED:String = "onAvatarInfoChanged";
      
      public static const AVATAR_SPRITE_CHANGED:String = "onAvatarSpriteChanged";
      
      public static const AVATAR_SPRITE_COMPLETED:String = "onAvatarSpriteCompleted";
      
      public static const CLOTHES_SELECTED:String = "onClothesSelected";
      
      public static const AVATAR_SPRITE_CHANGED_BEFORE:String = "onAvatarSpriteChangedBefore";
      
      private var _params:Object;
      
      public function AvatarEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

