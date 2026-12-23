// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.action
{
   import mmo.framework.comm.SocketClient;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.dressily.IDressily;
   import mmo.play.player.dressily.action.ActionCodeHelper;
   import mmo.play.player.sceneplayer.PlayerBase;
   
   public class ActionHelper
   {
      
      private var playerActionTimers:Object = {};
      
      public function ActionHelper()
      {
         super();
      }
      
      public function doAction(param1:String, param2:PlayerBase = null, param3:* = null, param4:* = null, param5:Boolean = true) : Boolean
      {
         if(param3 == null)
         {
            param3 = ActionPriority.NORMAL;
         }
         if(param4 == null)
         {
            param4 = -1;
         }
         var _loc6_:ActionParams = new ActionParams(param1,param2,param3,param4,param5);
         return this.doActionByParams(_loc6_);
      }
      
      public function doActionByParams(param1:ActionParams) : Boolean
      {
         if(!this.checkActionsPriority(param1))
         {
            return false;
         }
         var _loc2_:IDressily = param1.player as IDressily;
         if(_loc2_ == null)
         {
            return false;
         }
         if(this.checkActionMutex(param1.action,_loc2_.currentAction()))
         {
            return false;
         }
         var _loc3_:ActionTimer = this.playerActionTimers[param1.player.name];
         if(_loc3_ != null)
         {
            _loc3_.dispose();
            delete this.playerActionTimers[param1.player.name];
         }
         _loc2_.action(param1.action);
         if(param1.sendAction)
         {
            SocketClient.instance.sendAction(param1.action);
         }
         if(param1.duration > 0)
         {
            _loc3_ = new ActionTimer();
            this.playerActionTimers[param1.player.name] = _loc3_;
            _loc3_.doAction(param1,ActionCodeHelper.getDirectionFromAction(_loc2_.currentAction()));
         }
         return true;
      }
      
      public function cancleAction() : void
      {
         var _loc1_:ActionTimer = this.playerActionTimers[PlayerManager.getInstance().myPlayer.name];
         if(_loc1_ != null)
         {
            _loc1_.cancelAction();
         }
      }
      
      public function dispose() : void
      {
         var _loc1_:ActionTimer = this.playerActionTimers[PlayerManager.getInstance().myPlayer.name];
         if(_loc1_ != null)
         {
            _loc1_.dispose();
         }
      }
      
      private function checkActionsPriority(param1:ActionParams) : Boolean
      {
         var _loc2_:ActionTimer = this.playerActionTimers[param1.player.name];
         if(_loc2_ == null)
         {
            return true;
         }
         if(_loc2_.action == null)
         {
            return true;
         }
         if(_loc2_.action.priority < param1.priority)
         {
            return true;
         }
         return false;
      }
      
      private function checkActionMutex(param1:String, param2:String) : Boolean
      {
         if(param2 == "dance")
         {
            return false;
         }
         if(ActionCodeHelper.isSitting(param1))
         {
            if(param2 == null || param2 == "")
            {
               return false;
            }
            if(!ActionCodeHelper.isSitting(param2) && !ActionCodeHelper.isStanding(param2))
            {
               return true;
            }
         }
         return false;
      }
   }
}

