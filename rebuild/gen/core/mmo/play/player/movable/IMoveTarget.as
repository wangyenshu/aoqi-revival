// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import flash.display.Sprite;
   
   public interface IMoveTarget extends IMovable
   {
      
      function get targetSymbol() : Sprite;
      
      function get moveController() : IMoveController;
   }
}

