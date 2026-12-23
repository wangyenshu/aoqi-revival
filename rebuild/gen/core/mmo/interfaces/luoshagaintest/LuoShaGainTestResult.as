// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luoshagaintest
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class LuoShaGainTestResult
   {
      
      public static const SUCCESS:int = 1;
      
      public static const REACH_DAILY_LIMIT:int = -1;
      
      public static const NOT_ENOUGH_MATERIAL:int = -2;
      
      public static const NO_SUCH_SPIRIT:int = -3;
      
      public static const HAS_NOT_SUMMON:int = -4;
      
      public static const HAS_BEAT:int = -5;
      
      public static const HAS_SUMMON:int = -6;
      
      public static const BATTLE_ERROR:int = -7;
      
      private static const res2msg:HashMap = new HashMap();
      
      res2msg.add(REACH_DAILY_LIMIT,"你今天已经挑战过了，请明天再来吧！");
      res2msg.add(NOT_ENOUGH_MATERIAL,"你没有足够的奥运牌喔！");
      res2msg.add(NO_SUCH_SPIRIT,"你挑战的战魂不存在喔！");
      res2msg.add(HAS_NOT_SUMMON,"你还没有召唤任何战魂喔！");
      res2msg.add(HAS_BEAT,"你已经击败了这个战魂！");
      res2msg.add(HAS_SUMMON,"你已经召唤了这个战魂！");
      res2msg.add(BATTLE_ERROR,"挑战战魂有误，请重试！");
      
      public function LuoShaGainTestResult()
      {
         super();
      }
      
      public static function handleError(param1:int) : String
      {
         if(param1 == SUCCESS)
         {
            return "";
         }
         if(!res2msg.containsKey(param1))
         {
            return "战魂系统错误：" + param1;
         }
         return res2msg.getValue(param1);
      }
   }
}

