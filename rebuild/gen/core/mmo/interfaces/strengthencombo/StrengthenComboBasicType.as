// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   public class StrengthenComboBasicType
   {
      
      public static var _allValues:Array = [];
      
      public static const LEVEL_MAX:StrengthenComboBasicType = create(11,"满级|#PET#升至满级","level_max_set");
      
      public static const LEVEL_GIVEN:StrengthenComboBasicType = create(12,"升至#level#级|#PET#升至#level#级","level_given_set");
      
      public static const GIFTED_CHAOFANRUSHENG:StrengthenComboBasicType = create(61,"超凡入圣|#PET#天赋升至超凡入圣","gifted_chaofanrusheng_set",6002);
      
      public static const GIFTED_PERFECT:StrengthenComboBasicType = create(62,"完美天赋|#PET#升至完美天赋","gifted_perfect_set",6001);
      
      public static const GIFTED_WANGZHEWUDI:StrengthenComboBasicType = create(63,"王者无敌天赋|#PET#天赋升至王者无敌","gifted_wangzhewudi_set");
      
      public static const STARGOD_ALL_GOLD_MAX_WITHC:StrengthenComboBasicType = create(31,"满金星+万变金星|#PET#装备满金星+万变金星","stargod_all_gold_max_withc_set",-3101);
      
      public static const STARGOD_ALL_RED_MAX_WITHC:StrengthenComboBasicType = create(32,"满红星+万变红星|#PET#装备满红星+万变红星","stargod_all_red_max_set",-3102);
      
      public static const STARGOD_SINGLE_CHANGEABLE_RED:StrengthenComboBasicType = create(33,"万变红星|#PET#装备万变红星","stargod_single_changeable_red_set",3002);
      
      public static const STARGOD_SINGLE_RED:StrengthenComboBasicType = create(34,"1个红色星神|#PET#装备一颗自选红色星神","stargod_single_red",3001);
      
      public static const STARGOD_SINGLE_RED_GIVEN:StrengthenComboBasicType = create(35,"1个指定红色星神|#PET#装备一颗指定红色星神","stargod_single_red_given");
      
      public static const STARGOD_SINGLE_SLOT_GIVEN_MORE:StrengthenComboBasicType = create(36,"1个星神槽升#level#级|#PET#1个星神槽升#level#级","stargod_single_slot_given");
      
      public static const STARGOD_SINGLE_GOLD:StrengthenComboBasicType = create(37,"1个金色星神|#PET#装备一颗自选金色星神","stargod_single_gold");
      
      public static const STARGOD_SINGLE_RED_LIMITED:StrengthenComboBasicType = create(39,"1个红色星神|#PET#装备一颗自选红色星神（含限定）","stargod_single_red_limited");
      
      public static const EQUIPMENT_ALL_COMMON_MAX:StrengthenComboBasicType = create(21,"满普通源兽","equipment_all_common_max_set",-2101);
      
      public static const EQUIPMENT_ALL_PERFECT_MAX:StrengthenComboBasicType = create(22,"满完美源兽","equipment_all_perfect_max_set",-2102);
      
      public static const EQUIPMENT_SINGLE_EXCLUSIVE:StrengthenComboBasicType = create(23,"1个#level#星专属源兽","equipment_single_exclusive",0,true);
      
      public static const EQUIPMENT_SINGLE_GIVEN:StrengthenComboBasicType = create(24,"1个#level#星指定源兽","equipment_single_given");
      
      public static const EQUIPMENT_SINGLE_COMMON:StrengthenComboBasicType = create(25,"1个#level#星普通源兽","equipment_single_common");
      
      public static const STONE_ALL:StrengthenComboBasicType = create(51,"5个#level#级传说石","stone_all_set",5001);
      
      public static const STONE_ALL_GIVEN:StrengthenComboBasicType = create(52,"5个#level#级传说石","stone_all_given");
      
      public static const STONE_SINGLE_GIVEN:StrengthenComboBasicType = create(53,"1个#level#级传说石","stone_single_given");
      
      public static const BADGE_ALL_MAX:StrengthenComboBasicType = create(41,"满级元魂|#PET#元魂升至满级","badge_all_max",-4101);
      
      public static const BADGE_ALL_ACTIVATE:StrengthenComboBasicType = create(42,"元魂觉醒|#PET#元魂觉醒","badge_all_activate",-4102);
      
      public static const BADGE_SINGLE_MAX:StrengthenComboBasicType = create(43,"1个满级元魂|#PET#升级一个元魂至满级","badge_single_max",0,true);
      
      public static const BADGE_SINGLE_ACTIVATE:StrengthenComboBasicType = create(44,"1个觉醒元魂|#PET#觉醒一个元魂","badge_single_activate",4002,true);
      
      public static const BADGE_MAX_AND_ACTIVATE:StrengthenComboBasicType = create(10041,"满元魂|#PET#装备满元魂","badge_max_and_activate");
      
      public static const ASTROLABE_TRACE_JUNIOR:StrengthenComboBasicType = create(81,"激活1个内圈星迹|#PET#激活1个内圈星迹","astrolabe_trace_junior",8001);
      
      public static const ASTROLABE_TRACE_SENIOR:StrengthenComboBasicType = create(82,"激活1个外圈星迹|#PET#激活1个外圈星迹","astrolabe_trace_senior",8002);
      
      public static const ASTROLABE_TRACE_EXCLUSIVE:StrengthenComboBasicType = create(83,"激活1个专属星迹|#PET#激活1个专属星迹","astrolabe_trace_exclusive",8003);
      
      public static const ASTROLABE_CHAIN:StrengthenComboBasicType = create(84,"激活1条星迹|#PET#激活1条星迹","astrolabe_chain",8004);
      
      public static const ASTROLABE_ALL_WITHOUT_E:StrengthenComboBasicType = create(85,"满普通星迹|#PET#装备满普通星迹","astrolabe_all_without_e",8005);
      
      public static const ASTROLABE_ALL:StrengthenComboBasicType = create(86,"满星迹|#PET#装备满星迹","astrolabe_all");
      
      public static const ASTROLABE_BREAK:StrengthenComboBasicType = create(89,"星迹突破|#PET#星迹突破","astrolabe_break",8007);
      
      public static const ASTROLABE_ALL_AND_BREAK_WITHOUT_E:StrengthenComboBasicType = create(10081,"满普通星迹+星轮突破|#PET#装备满普通星迹+星轮突破","astrolabe_all_and_break_without_e");
      
      public static const ASTROLABE_ALL_AND_BREAK:StrengthenComboBasicType = create(10082,"满星迹+星轮突破|#PET#装备满星迹+星轮突破","astrolabe_all_and_break");
      
      public static const SACREDEQUIP_STAR_GIVEN:StrengthenComboBasicType = create(90,"源兽神觉升至#level#星|#PET#源兽神觉升至#level#星","sacredequip_star_given");
      
      public static const SACREDEQUIP_STAR_MAX:StrengthenComboBasicType = create(91,"源兽神觉升至满星|#PET#源兽神觉升至满星","sacredequip_star_max",9001);
      
      public static const SACREDEQUIP_STAGE_GIVEN_MORE:StrengthenComboBasicType = create(92,"源兽神觉提升#level#阶|#PET#源兽神觉提升#level#阶","sacredequip_stage_given_more",9002);
      
      public static const SACREDEQUIP_STAGE_GIVEN:StrengthenComboBasicType = create(93,"源兽神觉升至#level#阶|#PET#源兽神觉升至#level#阶","sacredequip_stage_given");
      
      public static const SACREDEQUIP_STAGE_MAX:StrengthenComboBasicType = create(94,"源兽神觉升至满阶|#PET#源兽神觉升至满阶","sacredequip_stage_max",9003);
      
      public static const SACREDEQUIP_STAGE_ONE_INEXPENSIVE:StrengthenComboBasicType = create(95,"源兽神觉提升1阶|#PET#源兽神觉提升1阶","sacredequip_stage_one_inexpensive",9005);
      
      public static const SACREDEQUIP_ALL_MAX:StrengthenComboBasicType = create(10091,"源兽神觉满星满阶|#PET#源兽神觉升至满星满阶","sacredequip_all_max");
      
      private var _index:int;
      
      private var _desc:String;
      
      private var _engDesc:String;
      
      private var _displayType:int;
      
      private var _continuous:Boolean;
      
      public function StrengthenComboBasicType()
      {
         super();
      }
      
      private static function create(param1:int, param2:String, param3:String, param4:int = 0, param5:Boolean = false) : StrengthenComboBasicType
      {
         var _loc6_:StrengthenComboBasicType = new StrengthenComboBasicType();
         _loc6_._index = param1;
         _loc6_._desc = param2;
         _loc6_._engDesc = param3;
         _loc6_._displayType = param4;
         _loc6_._continuous = param5;
         _allValues.push(_loc6_);
         return _loc6_;
      }
      
      internal static function getTypeById(param1:int) : StrengthenComboBasicType
      {
         var _loc2_:StrengthenComboBasicType = null;
         for each(_loc2_ in _allValues)
         {
            if(_loc2_._index == param1)
            {
               return _loc2_;
            }
         }
         throw new Error("invalid comboBasicTypeId: " + param1);
      }
      
      public function get desc() : String
      {
         return this.getDesc(false);
      }
      
      public function getDesc(param1:Boolean, param2:String = "") : String
      {
         var _loc3_:Array = this._desc.split("|");
         var _loc4_:String = param1 ? _loc3_[_loc3_.length - 1] : _loc3_[0];
         return _loc4_.replace("#PET#",param2);
      }
      
      public function containsElement(param1:String) : Boolean
      {
         return this._engDesc.indexOf(param1) != -1;
      }
      
      public function get presetedDisplayType() : StrengthenComboDisplayType
      {
         return StrengthenComboDisplayType.getTypeById(this._displayType);
      }
      
      public function get continuous() : Boolean
      {
         return this._continuous;
      }
   }
}

