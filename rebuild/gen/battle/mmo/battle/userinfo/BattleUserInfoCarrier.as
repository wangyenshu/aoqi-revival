// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.userinfo
{
   public class BattleUserInfoCarrier
   {
      
      private static const DEFAULT:IBattleUserInfo = new BattleUserInfoDefault();
      
      private static var sSpec:IBattleUserInfo = null;
      
      public function BattleUserInfoCarrier()
      {
         super();
      }
      
      public static function get i() : IBattleUserInfo
      {
         if(BattleUserInfoCarrier.sSpec != null)
         {
            return BattleUserInfoCarrier.sSpec;
         }
         return BattleUserInfoCarrier.DEFAULT;
      }
      
      public static function setSpec(param1:Object) : void
      {
         BattleUserInfoCarrier.sSpec = param1 == null ? null : new BattleUserInfoSpec(param1);
      }
      
      public static function isDefault() : Boolean
      {
         return BattleUserInfoCarrier.i === BattleUserInfoCarrier.DEFAULT;
      }
   }
}

