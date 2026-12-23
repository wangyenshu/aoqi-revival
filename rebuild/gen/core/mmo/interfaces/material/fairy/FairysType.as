// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy
{
   public class FairysType
   {
      
      public static const TypeNames:Object = {
         "水":1,
         "火":2,
         "草":3,
         "光":4,
         "暗":5,
         "心":6
      };
      
      public static const Water:int = 1;
      
      public static const Fire:int = 2;
      
      public static const Wood:int = 3;
      
      public static const Light:int = 4;
      
      public static const Dark:int = 5;
      
      public function FairysType()
      {
         super();
      }
      
      public static function getFairyTypeByTypeName(param1:String) : int
      {
         if(!TypeNames.hasOwnProperty(param1))
         {
            throw new Error("精灵类型名字有误：" + param1);
         }
         return TypeNames[param1];
      }
   }
}

