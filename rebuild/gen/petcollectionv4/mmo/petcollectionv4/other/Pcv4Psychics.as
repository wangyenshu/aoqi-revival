// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.other
{
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.dt.EnumSupport;
   import mmo.common.utils.petrace.PetRaceUtil;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petcollection.IPetCollectionPsychics;
   import mmo.petcollectionv4.logic.Pcv4StrLogicPack;
   import mmo.petcollectionv4.update.Pcv4PsychicsConfig;
   
   public class Pcv4Psychics implements IPetCollectionPsychics
   {
      
      private static const ENUM_SUPPORT:EnumSupport = new EnumSupport({});
      
      private static var sValue:Pcv4Psychics = null;
      
      private static var sValues:Vector.<Pcv4Psychics> = new Vector.<Pcv4Psychics>();
      
      Pcv4PsychicsConfig.DEFINES.forEach(enum__);
      
      private var _id:int;
      
      private var _raceId:int;
      
      private var _era:String;
      
      private var _logic:String;
      
      private var _description:String;
      
      private var _relatives:String;
      
      private var _tag:String;
      
      private var _formDesc:String;
      
      private var _formId:int;
      
      private var _relativesC:Pcv4Relatives = null;
      
      private var _logicPack:Pcv4StrLogicPack = null;
      
      public function Pcv4Psychics(param1:Object)
      {
         var _loc2_:String = null;
         super();
         ENUM_SUPPORT.check();
         for(_loc2_ in param1)
         {
            this["_" + _loc2_] = ENUM_SUPPORT.initField(this,param1,_loc2_);
         }
      }
      
      public static function values() : Vector.<Pcv4Psychics>
      {
         return sValues.concat();
      }
      
      public static function valueOfRaceId(param1:int) : Pcv4Psychics
      {
         var _loc2_:int = 0;
         while(_loc2_ < sValues.length)
         {
            if(sValues[_loc2_].raceId == param1)
            {
               return sValues[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : Pcv4Psychics
      {
         var _loc2_:int = 0;
         while(_loc2_ < sValues.length)
         {
            if(sValues[_loc2_]._id == param1)
            {
               return sValues[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public static function valuesOfPetRaceId(param1:int) : Array
      {
         var _loc4_:int = 0;
         var _loc5_:Pcv4Psychics = null;
         var _loc2_:Array = Pcv4PsychicsConfig.PSYCHICS_BY_RACE_ID[param1] as Array;
         var _loc3_:Array = [];
         if(_loc2_ == null)
         {
            return _loc3_;
         }
         for each(_loc4_ in _loc2_)
         {
            _loc5_ = valueOfId(_loc4_);
            if(_loc5_ != null)
            {
               _loc3_.push(_loc5_);
            }
         }
         return _loc3_;
      }
      
      private static function enum__(param1:Object, param2:int, param3:Array) : Pcv4Psychics
      {
         ENUM_SUPPORT.lock = false;
         sValue = new Pcv4Psychics(param1);
         ENUM_SUPPORT.lock = true;
         sValues.unshift(sValue);
         return sValue;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get simpleName() : String
      {
         var _loc1_:Array = ActUtil.getPetNameByRaceId(this._raceId).split("·");
         return _loc1_[_loc1_.length - 1];
      }
      
      public function get era() : String
      {
         return this._era;
      }
      
      public function get description() : String
      {
         return this._description;
      }
      
      public function get relativesC() : Pcv4Relatives
      {
         if(!this._relativesC)
         {
            this._relativesC = new Pcv4Relatives(this._relatives);
         }
         return this._relativesC;
      }
      
      public function get logicPackC() : Pcv4StrLogicPack
      {
         if(!this._logicPack)
         {
            this._logicPack = Pcv4StrLogicPack.createByStr(this._logic);
         }
         return this._logicPack;
      }
      
      public function get tag() : String
      {
         return this._tag;
      }
      
      public function get formDesc() : String
      {
         return this._formDesc;
      }
      
      public function get formId() : int
      {
         return this._formId;
      }
      
      public function contains(param1:PetDictionaryDataItem) : Boolean
      {
         var _loc3_:int = 0;
         var _loc2_:Array = Pcv4PsychicsConfig.PSYCHICS_BY_RACE_ID[param1.raceId] as Array;
         if(_loc2_ != null && _loc2_.indexOf(this._id) != -1)
         {
            return true;
         }
         if(param1.isSkin())
         {
            _loc3_ = int(PetRaceUtil.getSkinPetRealRaceId(param1.raceId));
            _loc2_ = Pcv4PsychicsConfig.PSYCHICS_BY_RACE_ID[_loc3_] as Array;
            return _loc2_ != null && _loc2_.indexOf(this._id) != -1;
         }
         return false;
      }
   }
}

