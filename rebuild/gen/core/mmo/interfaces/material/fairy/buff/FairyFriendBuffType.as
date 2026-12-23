// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.buff
{
   public class FairyFriendBuffType
   {
      
      private static const LeftCornerTypeNames:Object = {
         "水":1,
         "火":2,
         "草":3,
         "光":4,
         "暗":5,
         "无":6,
         "向下箭头":7
      };
      
      private static const MiddleCornerTypeNames:Object = {
         "无":0,
         "攻击":1,
         "防御护甲":2,
         "回复":3,
         "生命":4,
         "中毒状态":5,
         "延迟攻击状态":6
      };
      
      public static const Act_Effect_All:String = "全体";
      
      public static const Act_Effect_Single:String = "单体";
      
      public static const Friend_Pos:String = "我方";
      
      public static const Enemy_Pos:String = "敌方";
      
      public function FairyFriendBuffType()
      {
         super();
      }
      
      public static function getBuffLeftCornerTypeByName(param1:String) : int
      {
         if(!LeftCornerTypeNames.hasOwnProperty(param1))
         {
            throw new Error("left cornor 没有此类型名字" + param1);
         }
         return LeftCornerTypeNames[param1];
      }
      
      public static function getBuffMiddleCornerTypeByName(param1:String) : int
      {
         if(!MiddleCornerTypeNames.hasOwnProperty(param1))
         {
            throw new Error("middle cornor 没有此类型名字" + param1);
         }
         return MiddleCornerTypeNames[param1];
      }
   }
}

