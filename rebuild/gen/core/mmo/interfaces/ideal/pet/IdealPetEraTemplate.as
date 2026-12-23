// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet
{
   public class IdealPetEraTemplate
   {
      
      public static var _allValues:Array = [];
      
      public static const LEVEL:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.LEVEL,"等级",0);
      
      public static const GIFTED_CHAOFANRUSHENG:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.GIFTED,"超凡入圣天赋",1);
      
      public static const EQUIPMENT_COMMON:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.EQUIPMENT,"满普通源兽",2);
      
      public static const EQUIPMENT_REC:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.EQUIPMENT,"满最高源兽",3);
      
      public static const LEGEND_STONE_REC:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.LEGEND_STONE,"满传说石",4);
      
      public static const STARGOD_REC_GOLD:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.STARGOD,"推荐金星（不配万变）",5);
      
      public static const STARGOD_CHANGEABLE_GOLD:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.STARGOD_CHANGEABLE,"万变金星",6);
      
      public static const STARGOD_REC_RED:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.STARGOD,"推荐红星（不配万变）",7);
      
      public static const STARGOD_CHANGEABLE_RED:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.STARGOD_CHANGEABLE,"万变红星",8);
      
      public static const BADGE_COMMON:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.BADGE,"满普通元魂",9);
      
      public static const BADGE_MAX:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.BADGE,"满最高元魂",10);
      
      public static const ASTROLABE_COMMON:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.ASTROLABE,"满普通星迹",11);
      
      public static const ASTROLABE_REC:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.ASTROLABE,"推荐星迹",12);
      
      public static const SACRED_EQUIPMENT_COMMON:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.SACRED_EQUIPMENT,"源兽神觉满星一阶",13);
      
      public static const SACRED_EQUIPMENT_MAX:IdealPetEraTemplate = IdealPetEraTemplate.create(IdealPetEraDefine.SACRED_EQUIPMENT,"源兽神觉满星满阶",14);
      
      private var _era:IdealPetEraDefine;
      
      private var _name:String;
      
      private var _dataIndex:int;
      
      public function IdealPetEraTemplate()
      {
         super();
      }
      
      private static function create(param1:IdealPetEraDefine, param2:String, param3:int) : IdealPetEraTemplate
      {
         var _loc4_:IdealPetEraTemplate = new IdealPetEraTemplate();
         _loc4_._era = param1;
         _loc4_._name = param2;
         _loc4_._dataIndex = param3;
         _allValues.push(_loc4_);
         return _loc4_;
      }
      
      public function get era() : IdealPetEraDefine
      {
         return this._era;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get dataIndex() : int
      {
         return this._dataIndex;
      }
   }
}

