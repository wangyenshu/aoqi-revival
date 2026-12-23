// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.utils.Dictionary;
   import mmo.interfaces.IService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   
   public interface IAvatarService extends IService
   {
      
      function getSceneAvatarProxy(param1:Dictionary = null) : ISceneAvatarProxy;
      
      function getAlbumAvatarProxy(param1:Boolean = false) : IAlbumAvatarProxy;
      
      function setAdditionalClothes(param1:String) : void;
      
      function setAdditionalRidePetClothes(param1:String, param2:int) : void;
      
      function clearAdditionalClothes(param1:String) : void;
      
      function getClothesIcon(param1:int, param2:int = -1, param3:int = -1, param4:Function = null) : Sprite;
      
      function get additionalClothes() : String;
      
      function getHeadIcon(param1:String = null, param2:String = null, param3:int = 0, param4:Boolean = false, param5:Boolean = true, param6:Boolean = false, param7:Boolean = false, param8:int = -1) : Sprite;
      
      function getHeadIconByAvtarInfo(param1:AvatarInfo, param2:int = 0, param3:Boolean = false, param4:Boolean = true, param5:Boolean = false, param6:Boolean = false, param7:int = -1) : Sprite;
      
      function getHalfAvatar(param1:Number, param2:Number, param3:AvatarInfo = null, param4:Boolean = false, param5:Boolean = true, param6:Boolean = false, param7:Boolean = true, param8:Function = null) : Sprite;
      
      function getFullAvatar(param1:Number = 100, param2:Number = 100, param3:AvatarInfo = null, param4:Boolean = false, param5:Boolean = true, param6:Boolean = true, param7:Function = null) : Sprite;
      
      function getBatchQQIconUrl(param1:Array, param2:Function) : void;
      
      function loadQQIconByUrl(param1:String, param2:Sprite, param3:Number = 0, param4:Number = 0, param5:Number = 0, param6:Number = 0) : void;
      
      function getSuitView(param1:int, param2:Array = null, param3:Number = 100, param4:Number = 100, param5:Boolean = false, param6:Boolean = true, param7:Boolean = false, param8:Boolean = false) : Sprite;
      
      function addHeadIconBorder(param1:DisplayObjectContainer, param2:AvatarInfo, param3:Number = 0, param4:int = -1) : void;
      
      function getMultiClothesView(param1:Array, param2:Array = null, param3:Number = 100, param4:Number = 100, param5:Boolean = false, param6:Boolean = true, param7:Boolean = false, param8:Boolean = false) : Sprite;
   }
}

