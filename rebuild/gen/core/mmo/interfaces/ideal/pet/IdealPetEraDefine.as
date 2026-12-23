// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet
{
   public class IdealPetEraDefine
   {
      
      public static var _allValues:Array = [];
      
      public static const LEVEL:IdealPetEraDefine = IdealPetEraDefine.create("等级");
      
      public static const GIFTED:IdealPetEraDefine = IdealPetEraDefine.create("天赋");
      
      public static const STARGOD:IdealPetEraDefine = IdealPetEraDefine.create("星神");
      
      public static const STARGOD_CHANGEABLE:IdealPetEraDefine = IdealPetEraDefine.create("万变星神");
      
      public static const EQUIPMENT:IdealPetEraDefine = IdealPetEraDefine.create("源兽");
      
      public static const LEGEND_STONE:IdealPetEraDefine = IdealPetEraDefine.create("满传说石");
      
      public static const BADGE:IdealPetEraDefine = IdealPetEraDefine.create("元魂");
      
      public static const ASTROLABE:IdealPetEraDefine = IdealPetEraDefine.create("星迹");
      
      public static const SACRED_EQUIPMENT:IdealPetEraDefine = IdealPetEraDefine.create("源兽神觉");
      
      private var _name:String;
      
      public function IdealPetEraDefine()
      {
         super();
      }
      
      private static function create(param1:String) : IdealPetEraDefine
      {
         var _loc2_:IdealPetEraDefine = new IdealPetEraDefine();
         _loc2_._name = param1;
         _allValues.push(_loc2_);
         return _loc2_;
      }
   }
}

