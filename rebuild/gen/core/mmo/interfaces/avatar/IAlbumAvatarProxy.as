// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.Clothes;
   
   public interface IAlbumAvatarProxy extends IAvatarProxy
   {
      
      function replace(param1:DisplayObject) : Sprite;
      
      function getSpriteForFixed(param1:int, param2:int) : Sprite;
      
      function dressUp(param1:Clothes) : void;
      
      function takeOff(param1:Clothes) : void;
      
      function setAvatarInfoWithCustomParts(param1:AvatarInfo, param2:Array, param3:Boolean = true) : void;
      
      function getClothSkins() : Array;
   }
}

