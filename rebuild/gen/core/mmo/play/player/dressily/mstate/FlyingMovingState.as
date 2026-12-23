// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily.mstate
{
   import mmo.interfaces.movestate.MoveStateType;
   
   public class FlyingMovingState implements IMovingState
   {
      
      public function FlyingMovingState()
      {
         super();
      }
      
      public function decorateAction(param1:String) : String
      {
         return param1 + "f";
      }
      
      public function get state() : String
      {
         return MoveStateType.FLY;
      }
   }
}

