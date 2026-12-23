// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily.mstate
{
   import mmo.interfaces.movestate.MoveStateType;
   
   public class RidingMovingState implements IMovingState
   {
      
      public function RidingMovingState()
      {
         super();
      }
      
      public function decorateAction(param1:String) : String
      {
         return param1 + "r";
      }
      
      public function get state() : String
      {
         return MoveStateType.RIDE;
      }
   }
}

