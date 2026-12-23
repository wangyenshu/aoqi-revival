// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.buff
{
   public class FairyEnemyBuffType
   {
      
      private static const TypeNames:Object = {
         "破防":1,
         "毒":2,
         "蓄力":3
      };
      
      public static const DefenseBreak:int = 1;
      
      public static const Poison:int = 2;
      
      public static const ChangeAtk:int = 3;
      
      public function FairyEnemyBuffType()
      {
         super();
      }
      
      public static function getBuffTypeIdByName(param1:String) : int
      {
         if(!TypeNames.hasOwnProperty(param1))
         {
            throw new Error("敌方BUFF类型有误：" + param1);
         }
         return TypeNames[param1];
      }
   }
}

