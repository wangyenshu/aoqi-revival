// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   public class FairysUseType
   {
      
      public static const TypeNames:Object = {
         "平衡":1,
         "肉盾":2,
         "利爪":3,
         "治疗":4,
         "素材":5
      };
      
      public static const Balance:int = 1;
      
      public static const Defence:int = 2;
      
      public static const PhysicAttack:int = 3;
      
      public static const Recover:int = 4;
      
      public static const MagicAttack:int = 5;
      
      public function FairysUseType()
      {
         super();
      }
      
      public static function getFairyUseTypeByUseTypeName(param1:String) : int
      {
         if(!TypeNames.hasOwnProperty(param1))
         {
            throw new Error("精灵作用名字有误：" + param1);
         }
         return TypeNames[param1];
      }
   }
}

