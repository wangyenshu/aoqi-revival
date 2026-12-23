// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.material.clothes.AvatarInfo;
   
   public interface IAvatarProxy extends IDispose, IEventDispatcher
   {
      
      function setAvatarInfo(param1:AvatarInfo, param2:Boolean = true) : void;
      
      function getAvatarInfo() : AvatarInfo;
      
      function getSprite() : Sprite;
      
      function action(param1:String) : Boolean;
      
      function currentAction() : String;
      
      function get top() : Number;
   }
}

