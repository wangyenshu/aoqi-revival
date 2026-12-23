// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import mmo.interfaces.IDispose;
   
   public interface IMovablePositionProxy extends IDispose
   {
      
      function get x() : Number;
      
      function get y() : Number;
      
      function get direction() : int;
      
      function get destX() : int;
      
      function get destY() : int;
      
      function get nextX() : int;
      
      function get nextY() : int;
      
      function get currentX() : int;
      
      function get currentY() : int;
      
      function get walkSpeed() : int;
   }
}

