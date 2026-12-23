// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.player
{
   import com.adobe.utils.StringUtil;
   import flash.utils.Dictionary;
   import mmo.framework.comm.SocketClient;
   import mmo.interfaces.vip.VipTypes;
   import mmo.play.player.movable.strategy.MouseControlStrategy;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.player.sceneplayer.ScenePlayer;
   import mmo.play.player.sceneplayer.observer.MyPlayerObserver;
   import mmo.play.player.sceneplayer.observer.UserCardObserver;
   import mmo.socketserver.data.User;
   
   public class DefaultPlayerGenerator implements IPlayerGenerator
   {
      
      public function DefaultPlayerGenerator()
      {
         super();
      }
      
      public function getForbiddenAction() : Dictionary
      {
         return null;
      }
      
      public function generatePlayer(param1:String, param2:User, param3:int, param4:int) : PlayerBase
      {
         var _loc7_:String = null;
         var _loc5_:Dictionary = this.getForbiddenAction();
         var _loc6_:ScenePlayer = new ScenePlayer(param2.getName(),_loc5_,false);
         _loc6_.setAvatar(param2.getVariable("avatar"));
         if(param1 == SocketClient.instance.myUserName)
         {
            _loc6_.registerObserver(new UserCardObserver());
            _loc6_.setStrategy(new MouseControlStrategy());
            _loc6_.registerObserver(new MyPlayerObserver());
            _loc6_.addSelfSymbol();
         }
         else
         {
            _loc7_ = param2.getVariable("action") as String;
            if(_loc7_ != null && _loc7_.length > 0)
            {
               _loc6_.action(_loc7_);
            }
            _loc6_.registerObserver(new UserCardObserver());
         }
         _loc6_.setNickName(param2.getVariable("nn"));
         if(param2.getMemberType() == VipTypes.VIP)
         {
            _loc6_.initMemberFormat(StringUtil.isNullOrEmpty(param2.getVariable("88")));
         }
         _loc6_.jumpTo(param3,param4);
         return _loc6_;
      }
   }
}

