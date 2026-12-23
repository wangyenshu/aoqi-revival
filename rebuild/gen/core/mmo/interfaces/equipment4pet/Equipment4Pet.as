// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.equipment4pet
{
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.ServiceContainer;
   
   public class Equipment4Pet
   {
      
      private var _id:int;
      
      private var _defineId:int;
      
      private var _level:int;
      
      private var _curExp:int;
      
      private var _info:EInfo;
      
      public function Equipment4Pet(param1:int, param2:int, param3:int, param4:int, param5:int = 0, param6:String = "")
      {
         super();
         this._id = param1;
         this._defineId = param2;
         this._level = param4;
         this._curExp = param3;
         this.updateDefineInfo();
      }
      
      public static function createByInfo(param1:Object) : Equipment4Pet
      {
         return new Equipment4Pet(param1.eqi,param1.dpi,param1.exp,param1.lvl);
      }
      
      public static function createFromString(param1:String) : Equipment4Pet
      {
         var _loc2_:Array = param1.split("|");
         return new Equipment4Pet(-1,_loc2_[0],_loc2_[1],_loc2_[2],_loc2_[3],_loc2_[4]);
      }
      
      public static function checkCanReplace(param1:Equipment4Pet, param2:Equipment4Pet) : int
      {
         if(param1 == null && param2 != null)
         {
            return 0;
         }
         if(param2 == null)
         {
            return -2;
         }
         if(param1.defineId == param2.defineId)
         {
            if(param2.level <= param1.level)
            {
               return -1;
            }
            return 0;
         }
         return 0;
      }
      
      public function updateInfo(param1:Object) : void
      {
         this._curExp = param1.exp;
         this._level = param1.lvl;
         this._defineId = param1.edi;
         this.updateDefineInfo();
      }
      
      public function updateInfoByPropNameObj(param1:Object) : void
      {
         if(param1.hasOwnProperty("curExp"))
         {
            this._curExp = param1["curExp"];
         }
         if(param1.hasOwnProperty("level"))
         {
            this._level = param1["level"];
         }
         if(param1.hasOwnProperty("defineId"))
         {
            this._defineId = param1["defineId"];
         }
         this.updateDefineInfo();
      }
      
      private function updateDefineInfo() : void
      {
         var _loc1_:IEquipment4PetService = ServiceContainer.getService(IEquipment4PetService);
         this._info = _loc1_.getEquipmentInfoByDefineId(this._defineId);
      }
      
      public function toSequenString() : String
      {
         return "" + this._defineId + "|" + this._curExp + "|" + this._level + "|0|";
      }
      
      public function clone() : Equipment4Pet
      {
         return new Equipment4Pet(this._id,this._defineId,this._curExp,this._level,0,"");
      }
      
      public function isFullLevel() : Boolean
      {
         var _loc1_:IEquipment4PetService = ServiceContainer.getService(IEquipment4PetService);
         return _loc1_.getTopLevelByDefineId(this._defineId) <= this._level;
      }
      
      public function isExclusive() : Boolean
      {
         return this.info.isExclusive();
      }
      
      public function isFullRollValue() : Boolean
      {
         return false;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get defineId() : int
      {
         return this._defineId;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get curExp() : int
      {
         return this._curExp;
      }
      
      public function get info() : EInfo
      {
         return this._info;
      }
   }
}

