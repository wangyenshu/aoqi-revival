// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import mmo.interfaces.callback.FunCallInfo;
   
   public interface IMoveController extends IMovable
   {
      
      function addInnerEventHandler(param1:FunCallInfo) : void;
      
      function removeInnerEventHandler(param1:FunCallInfo) : void;
      
      function follow(param1:IMoveTarget, param2:Boolean = false) : void;
      
      function unFollow(param1:IMoveTarget) : void;
   }
}

