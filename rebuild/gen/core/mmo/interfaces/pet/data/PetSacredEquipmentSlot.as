// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.sacredequipment.ISacredEquipmentInfo;
   import mmo.interfaces.sacredequipment.ISacredEquipmentService;
   
   public class PetSacredEquipmentSlot
   {
      
      private static var _sacredEquipmentService:ISacredEquipmentService = null;
      
      private var _defineId:int;
      
      private var _starUpgradePlanId:int;
      
      private var _stageUpgradePlanId:int;
      
      private var _starLevel:int;
      
      private var _stageLevel:int;
      
      public function PetSacredEquipmentSlot(param1:int, param2:int, param3:int, param4:int, param5:int)
      {
         super();
         this._defineId = param1;
         this._starUpgradePlanId = param2;
         this._stageUpgradePlanId = param3;
         this._starLevel = param4;
         this._stageLevel = param5;
      }
      
      public static function parseServerInfo(param1:String) : PetSacredEquipmentSlot
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            throw new Error("Invalid PetSacredEquipmentSlot defineStr: " + param1);
         }
         var _loc2_:Array = param1.split("|");
         var _loc3_:String = _loc2_[0];
         var _loc4_:int = parseInt(_loc3_.split("#")[0]);
         var _loc5_:int = parseInt(_loc3_.split("#")[1]);
         var _loc6_:int = parseInt(_loc3_.split("#")[2]);
         var _loc7_:String = _loc2_[1];
         var _loc8_:int = parseInt(_loc7_.split(":")[0]);
         var _loc9_:int = parseInt(_loc7_.split(":")[1]);
         return new PetSacredEquipmentSlot(_loc4_,_loc5_,_loc6_,_loc8_,_loc9_);
      }
      
      public static function parseDefineStrAllowDefault(param1:String) : PetSacredEquipmentSlot
      {
         var _loc10_:String = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            throw new Error("Invalid PetSacredEquipmentSlot defineStr: " + param1);
         }
         var _loc2_:Array = param1.split("|");
         var _loc3_:String = _loc2_[0];
         var _loc4_:int = parseInt(_loc3_.split("#")[0]);
         var _loc5_:int = parseInt(_loc3_.split("#")[1]);
         var _loc6_:int = parseInt(_loc3_.split("#")[2]);
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         if(_loc2_.length > 1)
         {
            _loc10_ = _loc2_[1];
            _loc7_ = parseInt(_loc10_.split(":")[0]);
            _loc8_ = parseInt(_loc10_.split(":")[1]);
         }
         var _loc9_:PetSacredEquipmentSlot = new PetSacredEquipmentSlot(_loc4_,_loc5_,_loc6_,_loc7_,_loc8_);
         _loc9_.fixLevels();
         return _loc9_;
      }
      
      public function fixLevels() : void
      {
         this._starLevel = this._starLevel <= 0 ? this.sacredEquipmentInfo.maxStarLevel : this._starLevel;
         this._stageLevel = this._stageLevel <= 0 ? this.sacredEquipmentInfo.maxStageLevel : this._stageLevel;
      }
      
      public function get defineId() : int
      {
         return this._defineId;
      }
      
      public function get starUpgradePlanId() : int
      {
         return this._starUpgradePlanId;
      }
      
      public function get stageUpgradePlanId() : int
      {
         return this._stageUpgradePlanId;
      }
      
      public function get starLevel() : int
      {
         return this._starLevel;
      }
      
      public function get stageLevel() : int
      {
         return this._stageLevel;
      }
      
      public function get sacredEquipmentInfo() : ISacredEquipmentInfo
      {
         if(_sacredEquipmentService == null)
         {
            _sacredEquipmentService = ServiceContainer.getService(ISacredEquipmentService);
         }
         return _sacredEquipmentService.getSacredEquipmentInfo(this._defineId,this._starUpgradePlanId,this._stageUpgradePlanId);
      }
      
      public function get equipmentName() : String
      {
         return this.sacredEquipmentInfo.name;
      }
      
      public function get maxStarLevel() : int
      {
         return this.sacredEquipmentInfo.maxStarLevel;
      }
      
      public function get maxStageLevel() : int
      {
         return this.sacredEquipmentInfo.maxStageLevel;
      }
      
      public function get isStarLevelMax() : Boolean
      {
         return this._starLevel >= this.maxStarLevel;
      }
      
      public function get isStageLevelMax() : Boolean
      {
         return this._stageLevel >= this.maxStageLevel;
      }
   }
}

