// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.strengthencombo
{
   import com.adobe.utils.StringUtil;
   import mmo.loader.common.datastructures.HashMap;
   
   public class StrengthenComboItem
   {
      
      public static const GOLDDIAMOND_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_CHAOFANRUSHENG,StrengthenComboBasicType.STARGOD_ALL_GOLD_MAX_WITHC,StrengthenComboBasicType.EQUIPMENT_ALL_COMMON_MAX];
      
      public static const ZHIZUN_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_PERFECT,StrengthenComboBasicType.STARGOD_ALL_GOLD_MAX_WITHC,StrengthenComboBasicType.EQUIPMENT_ALL_COMMON_MAX,StrengthenComboBasicType.STONE_ALL];
      
      public static const DIANFENG_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_PERFECT,StrengthenComboBasicType.STARGOD_ALL_GOLD_MAX_WITHC,StrengthenComboBasicType.EQUIPMENT_ALL_COMMON_MAX,StrengthenComboBasicType.STONE_ALL,"4"];
      
      public static const SHENYUN_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_PERFECT,StrengthenComboBasicType.STARGOD_ALL_GOLD_MAX_WITHC,StrengthenComboBasicType.BADGE_ALL_MAX,StrengthenComboBasicType.SACREDEQUIP_STAR_MAX,StrengthenComboBasicType.SACREDEQUIP_STAGE_MAX];
      
      public static const PERFECT_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_PERFECT,StrengthenComboBasicType.STARGOD_ALL_GOLD_MAX_WITHC,StrengthenComboBasicType.EQUIPMENT_ALL_PERFECT_MAX,StrengthenComboBasicType.STONE_ALL,StrengthenComboBasicType.BADGE_ALL_MAX,StrengthenComboBasicType.BADGE_ALL_ACTIVATE,StrengthenComboBasicType.ASTROLABE_ALL,StrengthenComboBasicType.SACREDEQUIP_STAR_MAX,StrengthenComboBasicType.SACREDEQUIP_STAGE_MAX];
      
      public static const BEYOND_SET:Array = [StrengthenComboBasicType.LEVEL_MAX,StrengthenComboBasicType.GIFTED_PERFECT,StrengthenComboBasicType.STARGOD_ALL_RED_MAX_WITHC,StrengthenComboBasicType.EQUIPMENT_ALL_PERFECT_MAX,StrengthenComboBasicType.STONE_ALL,StrengthenComboBasicType.BADGE_ALL_MAX,StrengthenComboBasicType.BADGE_ALL_ACTIVATE,StrengthenComboBasicType.ASTROLABE_ALL,StrengthenComboBasicType.ASTROLABE_BREAK,StrengthenComboBasicType.SACREDEQUIP_STAR_MAX,StrengthenComboBasicType.SACREDEQUIP_STAGE_MAX];
      
      private var _basicParams:String;
      
      private var _paramsMap:HashMap;
      
      private var _basicContains:Vector.<StrengthenComboBasicType>;
      
      private var _displayType:StrengthenComboDisplayType;
      
      private var _compensation:String;
      
      public function StrengthenComboItem()
      {
         super();
      }
      
      public static function createByString(param1:String, param2:String = "", param3:String = "") : StrengthenComboItem
      {
         var _loc5_:String = null;
         var _loc6_:StrengthenComboBasicType = null;
         var _loc4_:StrengthenComboItem = new StrengthenComboItem();
         if(param1.indexOf("?") != -1)
         {
            _loc4_._basicParams = param1.split("?")[0];
            _loc4_._compensation = param1.split("?")[1];
         }
         else
         {
            _loc4_._basicParams = param1;
            _loc4_._compensation = param2;
         }
         _loc4_._paramsMap = new HashMap();
         _loc4_._basicContains = new Vector.<StrengthenComboBasicType>();
         for each(_loc5_ in param1.split("-"))
         {
            if(_loc5_.indexOf("$") == -1)
            {
               _loc4_._basicContains.push(StrengthenComboBasicType.getTypeById(parseInt(_loc5_)));
            }
            else
            {
               _loc6_ = StrengthenComboBasicType.getTypeById(parseInt(_loc5_.split("$")[0]));
               _loc4_._basicContains.push(_loc6_);
               _loc4_._paramsMap.add(_loc6_,_loc5_.split("$")[1]);
            }
         }
         _loc4_._displayType = StrengthenComboDisplayType.getTypeById(parseInt(param3));
         return _loc4_;
      }
      
      public static function createByBasic(param1:Array, param2:String = "", param3:StrengthenComboDisplayType = null) : StrengthenComboItem
      {
         var _loc6_:* = undefined;
         var _loc7_:StrengthenComboBasicType = null;
         var _loc4_:StrengthenComboItem = new StrengthenComboItem();
         _loc4_._paramsMap = new HashMap();
         _loc4_._basicContains = new Vector.<StrengthenComboBasicType>();
         var _loc5_:int = param1.length - 1;
         while(_loc5_ >= 0)
         {
            _loc6_ = param1[_loc5_];
            if(_loc6_ is String)
            {
               _loc7_ = param1[--_loc5_];
               _loc4_._basicContains.push(_loc7_);
               _loc4_._paramsMap.add(_loc7_,_loc6_);
            }
            else
            {
               _loc4_._basicContains.push(_loc6_ as StrengthenComboBasicType);
            }
            _loc5_--;
         }
         _loc4_._basicContains = _loc4_._basicContains.reverse();
         _loc4_._compensation = param2;
         _loc4_._displayType = param3 == null ? StrengthenComboDisplayType.SPARE_NULL : param3;
         return _loc4_;
      }
      
      public function get params() : String
      {
         return this._basicParams;
      }
      
      public function get displayType() : StrengthenComboDisplayType
      {
         return this._displayType;
      }
      
      public function get basicContains() : Vector.<StrengthenComboBasicType>
      {
         return this._basicContains;
      }
      
      public function get compensation() : String
      {
         return this._compensation;
      }
      
      public function getParams(param1:StrengthenComboBasicType) : String
      {
         return this._paramsMap.getValue(param1) == null ? "" : this._paramsMap.getValue(param1);
      }
      
      public function checkParamsLength(param1:StrengthenComboBasicType, param2:int) : void
      {
         if(Boolean(StringUtil.isNullOrEmpty(this.getParams(param1))) || this.getParams(param1).split(":").length < param2)
         {
            throw new Error("WRONG comboItem params: " + this._basicParams + ", " + this._displayType.desc);
         }
      }
      
      public function getParamsInInt(param1:StrengthenComboBasicType, param2:int, param3:int) : int
      {
         if(StringUtil.isNullOrEmpty(this.getParams(param1)))
         {
            return param3;
         }
         var _loc4_:Array = this.getParams(param1).split(":");
         if(param2 >= _loc4_.length)
         {
            return param3;
         }
         return parseInt(_loc4_[param2]);
      }
      
      public function autoFillDisplayType() : StrengthenComboItem
      {
         if(this._displayType.isEmpty)
         {
            if(this._basicContains.length == 1)
            {
               this._displayType = this._basicContains[0].presetedDisplayType;
            }
         }
         return this;
      }
   }
}

