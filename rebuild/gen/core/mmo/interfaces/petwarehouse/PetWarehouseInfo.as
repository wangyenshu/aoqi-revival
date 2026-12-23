// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petwarehouse
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBadge;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetLegendStone;
   import mmo.region.Translator;
   
   public class PetWarehouseInfo
   {
      
      protected var _nPetId:int;
      
      protected var _nRaceId:int;
      
      protected var _sName:String;
      
      protected var _sCustomName:String;
      
      protected var _nFaceId:int;
      
      protected var _nLevel:int;
      
      private var _nTime:Number;
      
      private var _nRank:int;
      
      protected var _nSummonerId:int;
      
      private var _nSummonedPetId:int;
      
      private var _nProficientId:int;
      
      private var _nProficientLevel:int;
      
      private var _sLegendStoneSequence:String;
      
      protected var _sBadge:String;
      
      private var _dictData:PetDictionaryDataItem = null;
      
      public function PetWarehouseInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : PetWarehouseInfo
      {
         return setInfo(new PetWarehouseInfo(),param1);
      }
      
      protected static function setInfo(param1:PetWarehouseInfo, param2:Object) : PetWarehouseInfo
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         param1._nPetId = int(param2.id);
         param1._nRaceId = int(param2.ri);
         param1._sName = Translator.translate(param2.n);
         param1._sCustomName = StringUtil.isNullOrEmpty(param2.customName) ? null : param2.customName;
         param1._nFaceId = int(param2.fr);
         param1._nLevel = int(param2.lv);
         param1._nTime = Number(param2.gd);
         param1._nRank = int(param2.pr);
         param1._nSummonedPetId = int(param2.sdpi);
         param1._nSummonerId = int(param2.srpi);
         if(!StringUtil.isNullOrEmpty(param2.cps))
         {
            _loc3_ = param2.cps;
            _loc4_ = _loc3_.split(":");
            param1._nProficientId = parseInt(_loc4_[0]);
            param1._nProficientLevel = parseInt(_loc4_[1]);
         }
         else
         {
            param1._nProficientId = 0;
            param1._nProficientLevel = 0;
         }
         if(!StringUtil.isNullOrEmpty(param2.lss))
         {
            param1._sLegendStoneSequence = param2.lss;
         }
         param1._sBadge = param2.badge;
         return param1;
      }
      
      public function get id() : int
      {
         return this._nPetId;
      }
      
      public function get raceId() : int
      {
         return this._nRaceId;
      }
      
      public function get name() : String
      {
         return this._sName;
      }
      
      public function get customName() : String
      {
         return this._sCustomName;
      }
      
      public function get faceId() : int
      {
         return this._nFaceId;
      }
      
      public function get level() : int
      {
         return this._nLevel;
      }
      
      public function get obtainTime() : Number
      {
         return this._nTime;
      }
      
      public function get rank() : int
      {
         return this._nRank;
      }
      
      public function get summonerId() : int
      {
         return this._nSummonerId;
      }
      
      public function get summonedPetId() : int
      {
         return this._nSummonedPetId;
      }
      
      public function get proficientId() : int
      {
         return this._nProficientId;
      }
      
      public function get proficientLevel() : int
      {
         return this._nProficientLevel;
      }
      
      public function get legendStone() : PetLegendStone
      {
         return new PetLegendStone(this._sLegendStoneSequence);
      }
      
      public function get petBadge() : PetBadge
      {
         if(StringUtil.isNullOrEmpty(this._sBadge))
         {
            return null;
         }
         return PetBadge.parseDefineStr(this._sBadge);
      }
      
      public function get dictData() : PetDictionaryDataItem
      {
         if(this._dictData == null)
         {
            this._dictData = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(this._nRaceId);
         }
         return this._dictData;
      }
   }
}

