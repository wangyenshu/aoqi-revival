// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.utils.Dictionary;
   import mmo.interfaces.pet.data.PetLegendStone;
   import mmo.interfaces.pet.data.PetLegendStoneSlot;
   
   public class LegendSkillDefine
   {
      
      public static const TRIGGER_UNAVAILABLE:int = 0;
      
      public static const TRIGGER_WITH_ITEM_GROUP:int = 1;
      
      public static const TRIGGER_WITH_ITEM_ID:int = 2;
      
      private static const TRIGGER_MAPPING:Dictionary = new Dictionary();
      
      private static function MAP_INT(... rest):int
      {
         return int(rest[0]);
      }
      initStatic();
      
      private var _id:int;
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _trigger:int;
      
      private var _triggerParam:String;
      
      private var _prop:String;
      
      private var _battlePower:int;
      
      private var _descX:String;
      
      private var _iconFrame:int;
      
      private var _effectName:String;
      
      private var _effectValue:String;
      
      public function LegendSkillDefine(param1:int, param2:String, param3:String, param4:int, param5:String, param6:String, param7:int, param8:String, param9:int, param10:String, param11:String)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._desc = param3;
         this._trigger = param4;
         this._triggerParam = param5;
         this._prop = param6;
         this._battlePower = param7;
         this._descX = param8;
         this._iconFrame = param9;
         this._effectName = param10;
         this._effectValue = param11;
      }
      
      private static function triggerWithItemGroup(param1:LegendSkillDefine, param2:PetLegendStone) : int
      {
         var _loc5_:PetLegendStoneSlot = null;
         var _loc3_:Array = (param1._triggerParam.split(":")[0] as String).split(",").map(MAP_INT);
         var _loc4_:int = 0;
         for each(_loc5_ in param2.slots)
         {
            if(!_loc5_.isEmpty())
            {
               if(_loc3_.indexOf(_loc5_.getLengedItemDefine().group.id) != -1)
               {
                  _loc4_ += _loc5_.level;
               }
            }
         }
         return _loc4_;
      }
      
      private static function triggerWithItemId(param1:LegendSkillDefine, param2:PetLegendStone) : int
      {
         var _loc5_:PetLegendStoneSlot = null;
         var _loc3_:Array = (param1._triggerParam.split(":")[0] as String).split(",").map(MAP_INT);
         var _loc4_:int = 0;
         for each(_loc5_ in param2.slots)
         {
            if(!_loc5_.isEmpty())
            {
               if(_loc3_.indexOf(_loc5_.defineId) != -1)
               {
                  _loc4_ += _loc5_.level;
               }
            }
         }
         return _loc4_;
      }
      
      private static function initStatic() : void
      {
         TRIGGER_MAPPING[TRIGGER_WITH_ITEM_GROUP] = triggerWithItemGroup;
         TRIGGER_MAPPING[TRIGGER_WITH_ITEM_ID] = triggerWithItemId;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get trigger() : int
      {
         return this._trigger;
      }
      
      public function get triggerParam() : String
      {
         return this._triggerParam;
      }
      
      public function get prop() : String
      {
         return this._prop;
      }
      
      public function get battlePower() : int
      {
         return this._battlePower;
      }
      
      public function get descX() : String
      {
         return this._descX;
      }
      
      public function get iconFrame() : int
      {
         return this._iconFrame;
      }
      
      public function get effectName() : String
      {
         return this._effectName;
      }
      
      public function get effectValue() : String
      {
         return this._effectValue;
      }
      
      public function computeLevelSum(param1:PetLegendStone) : int
      {
         var _loc2_:Function = TRIGGER_MAPPING[this._trigger];
         if(_loc2_ == null)
         {
            throw new Error("No logic for trigger " + this._trigger + ", check config please.");
         }
         return _loc2_(this,param1);
      }
      
      public function isAvailable(param1:int, param2:PetLegendStone) : Boolean
      {
         var _loc3_:Array = (this._triggerParam.split(":")[1] as String).split("-");
         var _loc4_:int = int(_loc3_[0]);
         var _loc5_:int = _loc3_.length > 1 ? int(_loc3_[1]) : int(_loc3_[0]);
         return param1 <= _loc5_ && param1 >= _loc4_;
      }
   }
}

