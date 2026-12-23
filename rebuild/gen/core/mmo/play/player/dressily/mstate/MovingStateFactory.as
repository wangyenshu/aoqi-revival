// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.dressily.mstate
{
   import mmo.loader.common.datastructures.HashMap;
   
   public final class MovingStateFactory
   {
      
      public static const NORMAL:IMovingState = new NormalMovingState();
      
      public static const FLY:IMovingState = new FlyingMovingState();
      
      public static const RIDE:IMovingState = new RidingMovingState();
      
      private static var StateHm:HashMap = new HashMap();
      
      StateHm.add(NORMAL.state,NORMAL);
      StateHm.add(FLY.state,FLY);
      StateHm.add(RIDE.state,RIDE);
      
      public function MovingStateFactory()
      {
         super();
      }
      
      public static function getIMovingState(param1:String) : IMovingState
      {
         return StateHm.getValue(param1);
      }
   }
}

