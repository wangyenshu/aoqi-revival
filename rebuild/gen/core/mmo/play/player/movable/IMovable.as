// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.movable
{
   import flash.events.IEventDispatcher;
   import mmo.interfaces.IDispose;
   import mmo.play.player.movable.strategy.IMovingStrategy;
   
   public interface IMovable extends IEventDispatcher, IDispose
   {
      
      function get isFreelyMove() : Boolean;
      
      function set isFreelyMove(param1:Boolean) : void;
      
      function set moveEase(param1:Function) : void;
      
      function set walkSpeed(param1:int) : void;
      
      function get walkSpeed() : int;
      
      function set walkSpeedScale(param1:Number) : void;
      
      function get walkSpeedScale() : Number;
      
      function get direction() : int;
      
      function get destX() : int;
      
      function get destY() : int;
      
      function get nextX() : int;
      
      function get nextY() : int;
      
      function get x() : Number;
      
      function get y() : Number;
      
      function set x(param1:Number) : void;
      
      function set y(param1:Number) : void;
      
      function get movability() : Boolean;
      
      function set movability(param1:Boolean) : void;
      
      function isMoving() : Boolean;
      
      function walkTo(param1:int, param2:int) : Object;
      
      function moveTo(param1:int, param2:int, param3:int = -1) : Object;
      
      function followTo(param1:int, param2:int, param3:int) : Object;
      
      function jumpTo(param1:int, param2:int) : Object;
      
      function stop() : Object;
      
      function setStrategy(param1:IMovingStrategy) : void;
      
      function moveFreely(param1:int, param2:int) : Object;
   }
}

