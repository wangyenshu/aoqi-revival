// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily
{
   import flash.display.DisplayObject;
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.play.player.dressily.mstate.IMovingState;
   
   public interface IDressily extends IDispose, IEventDispatcher
   {
      
      function get avatarSprite() : DisplayObject;
      
      function action(param1:String) : void;
      
      function currentAction() : String;
      
      function setAvatar(param1:Object) : void;
      
      function getAvatar() : AvatarInfo;
      
      function setSmoothing() : void;
      
      function setMovingState(param1:IMovingState, param2:Boolean = true) : void;
      
      function getMovingState() : IMovingState;
      
      function get top() : Number;
   }
}

