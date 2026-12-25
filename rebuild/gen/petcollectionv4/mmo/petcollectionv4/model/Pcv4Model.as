// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the 精灵图鉴 (a later module: the 2014 petcollection is lost) lists its hot 精灵 and its 超能 精灵 by race; those of later years are not in the 2012–2015 pet dictionary (getDataItemByRaceId answers null) and the panel stopped on them (#1009 in Pcv4Behalf.valueFromDicItem): they are left out.
package mmo.petcollectionv4.model
{
   import flash.utils.Dictionary;
   import mmo.common.utils.dt.mvc.Model;
   import mmo.config.ConfigReader;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.multipleformpet.IMultipleFormPetService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   import mmo.petcollectionv4.other.Pcv4Util;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4Model extends Model implements IPcv4Model
   {
      
      private var _petDicSvc:IPetDictionaryDataService;
      
      private var _changePetSkinSvc:IChangePetSkinService;
      
      private var _multiFormSvc:IMultipleFormPetService;
      
      private var _dicItems:Vector.<PetDictionaryDataItem>;
      
      private var _petBehalves:Vector.<Pcv4Behalf> = null;
      
      private var _psychicsBehalves:Vector.<Pcv4Behalf> = null;
      
      private var _summaryNum:int = -1;
      
      private var _raceIdEvoMap:Dictionary;
      
      private var _raceIdGroupMap:Dictionary;
      
      private var _raceIdGodAttrMap:Dictionary;
      
      private var _raceIdSkinSet:Dictionary;
      
      private var _raceIdMultiFormSet:Dictionary;
      
      private var _raceIdHavingSet:Dictionary;
      
      private var _hotPetRaceIds:Array;
      
      private var _inited:Boolean;
      
      public function Pcv4Model()
      {
         super(Pcv4ModelEvent);
      }
      
      private function initBase() : void
      {
         this._raceIdEvoMap = new Dictionary();
         this._raceIdGroupMap = new Dictionary();
         this._raceIdGodAttrMap = new Dictionary();
         this._raceIdSkinSet = new Dictionary();
         this._raceIdHavingSet = new Dictionary();
         this._raceIdMultiFormSet = new Dictionary();
         this._petDicSvc = forSvc(IPetDictionaryDataService);
         this._changePetSkinSvc = forSvc(IChangePetSkinService);
         this._multiFormSvc = forSvc(IMultipleFormPetService);
         this._hotPetRaceIds = ConfigReader.instance.hotPet.map(function(... rest):int
         {
            return int(rest[0]);
         });
      }
      
      public function init(param1:Object) : void
      {
         var dicItems:Vector.<PetDictionaryDataItem>;
         var dicItemsHotPet:Vector.<PetDictionaryDataItem>;
         var regexp:RegExp;
         var item:PetDictionaryDataItem = null;
         var raceId:int = 0;
         var battlePowerMap:Dictionary = null;
         var calMaxBattlePowerT:* = undefined;
         var hotPetRaceId:int = 0;
         var matcher:Array = null;
         var respData:Object = param1;
         this.initBase();
         dicItems = new Vector.<PetDictionaryDataItem>();
         dicItemsHotPet = new Vector.<PetDictionaryDataItem>();
         regexp = /[0-9]+-([0-9]+)#[0-9]+-([0-9]+)(#[0-9]+-([0-9]+))*/;
         for each(item in this._petDicSvc.getAllDatas())
         {
            if(Boolean(item.canSeeinBook) && this._hotPetRaceIds.indexOf(item.raceId) == -1)
            {
               dicItems.push(item);
            }
            if(item.beforeGodAttrRaceId != 0)
            {
               this._raceIdGodAttrMap[item.beforeGodAttrRaceId] = item;
            }
            if(item.groupRaceId != 0)
            {
               if(this._raceIdGroupMap[item.groupRaceId] == null)
               {
                  this._raceIdGroupMap[item.groupRaceId] = new Vector.<PetDictionaryDataItem>();
               }
               (this._raceIdGroupMap[item.groupRaceId] as Vector.<PetDictionaryDataItem>).push(item);
            }
            if(item.evolutionInfo != null && item.evolutionInfo != "")
            {
               if(Boolean(matcher = item.evolutionInfo.match(regexp)))
               {
                  if(matcher != null && matcher[1] != matcher[2] && matcher[2] != matcher[4] && matcher[1] != matcher[4])
                  {
                     if(item.raceId == int(matcher[2]))
                     {
                        this._raceIdEvoMap[int(matcher[1])] = item;
                     }
                     else if(item.raceId == int(matcher[4]))
                     {
                        this._raceIdEvoMap[int(matcher[2])] = item;
                     }
                  }
               }
            }
            if(item.sign != null && item.sign.indexOf("皮肤") != -1)
            {
               this._raceIdSkinSet[item.raceId] = true;
            }
            if(item.isDoubleFormPet())
            {
               this._multiFormSvc.getSwitchPetRaceIds(item.raceId).forEach(function(param1:int, ... rest):void
               {
                  if(param1 == item.raceId)
                  {
                     return;
                  }
                  if(_raceIdMultiFormSet[param1] == null)
                  {
                     _raceIdMultiFormSet[param1] = new Vector.<PetDictionaryDataItem>();
                  }
                  (_raceIdMultiFormSet[param1] as Vector.<PetDictionaryDataItem>).push(item);
               });
            }
         }
         for each(raceId in respData["rids"] as Array)
         {
            this._raceIdHavingSet[raceId] = true;
         }
         battlePowerMap = new Dictionary();
         calMaxBattlePowerT = function(param1:PetDictionaryDataItem):int
         {
            var _loc2_:Object = battlePowerMap[param1.raceId];
            if(_loc2_ == null)
            {
               _loc2_ = Pcv4Util.calMaxBattlePower(param1);
               battlePowerMap[param1.raceId] = _loc2_;
            }
            return int(_loc2_);
         };
         for each(hotPetRaceId in this._hotPetRaceIds)
         {
            // REVIVAL: a 精灵 of later years is not in the 2012–2015 pet dictionary
            if(this._petDicSvc.getDataItemByRaceId(hotPetRaceId) != null)
            {
               dicItemsHotPet.unshift(this._petDicSvc.getDataItemByRaceId(hotPetRaceId));
            }
         }
         dicItems.sort(function(param1:PetDictionaryDataItem, param2:PetDictionaryDataItem):int
         {
            return param2.raceId - param1.raceId;
         });
         this._dicItems = dicItemsHotPet.concat(dicItems);
         this._petBehalves = Pcv4Behalf.valuesFromDicItems(this._dicItems);
         this._petBehalves = this._petBehalves.filter(function(... rest):Boolean
         {
            return !(rest[0] as Pcv4Behalf).dicData.isSkin();
         });
         this._psychicsBehalves = new Vector.<Pcv4Behalf>();
         Pcv4Psychics.values().forEach(function(param1:Pcv4Psychics, ... rest):void
         {
            // REVIVAL: the 超能 精灵 of later years are not in the 2012–2015 pet dictionary
            if(_petDicSvc.getDataItemByRaceId(param1.raceId) != null)
            {
               _psychicsBehalves.push(Pcv4Behalf.valueFromDicItem(_petDicSvc.getDataItemByRaceId(param1.raceId)).setGimmick(param1.tag));
            }
         });
         this._inited = true;
      }
      
      public function getItems() : Vector.<Pcv4Behalf>
      {
         if(this._petBehalves == null)
         {
            this._petBehalves = Pcv4Behalf.valuesFromDicItems(this._dicItems);
            this._petBehalves = this._petBehalves.filter(function(... rest):Boolean
            {
               return !(rest[0] as Pcv4Behalf).dicData.isSkin();
            });
         }
         return this._petBehalves.concat();
      }
      
      public function getPetBehalves() : Vector.<Pcv4Behalf>
      {
         return this._petBehalves;
      }
      
      public function getPsychicsBehalves() : Vector.<Pcv4Behalf>
      {
         return this._psychicsBehalves;
      }
      
      public function hasGotItem(param1:Pcv4Behalf) : Boolean
      {
         return this.hasGotPetI(param1.dicData);
      }
      
      public function hasGotPet(param1:int) : Boolean
      {
         return this.hasGotPetI(this._petDicSvc.getDataItemByRaceId(param1));
      }
      
      public function hasGotPetI(param1:PetDictionaryDataItem, param2:Boolean = false) : Boolean
      {
         if(this.hasRaceId(param1.raceId))
         {
            return true;
         }
         if(this.hasGotPetInSkinLink(param1))
         {
            return true;
         }
         if(this.hasGotPetInEvoLink(param1))
         {
            return true;
         }
         if(this.hasGotPetInGroupLink(param1))
         {
            return true;
         }
         if(this.hasGotPetInGodAttrLink(param1))
         {
            return true;
         }
         if(!param2 && this.hasGotPetInMultiFormLink(param1))
         {
            return true;
         }
         return false;
      }
      
      private function hasGotPetInSkinLink(param1:PetDictionaryDataItem) : Boolean
      {
         if(this._raceIdSkinSet[param1.raceId] != null)
         {
            return this._changePetSkinSvc.checkHadGotSkinByRaceId(param1.raceId);
         }
         return false;
      }
      
      private function hasGotPetInEvoLink(param1:PetDictionaryDataItem) : Boolean
      {
         var _loc2_:PetDictionaryDataItem = null;
         _loc2_ = this._raceIdEvoMap[param1.raceId];
         if(_loc2_ != null)
         {
            while(this._raceIdEvoMap[_loc2_.raceId] != null)
            {
               _loc2_ = this._raceIdEvoMap[_loc2_.raceId];
            }
            if(this.hasRaceId(_loc2_.raceId))
            {
               return true;
            }
         }
         return false;
      }
      
      private function hasGotPetInGroupLink(param1:PetDictionaryDataItem) : Boolean
      {
         var _loc2_:PetDictionaryDataItem = null;
         var _loc3_:Vector.<PetDictionaryDataItem> = null;
         _loc3_ = this._raceIdGroupMap[param1.raceId];
         if(_loc3_ != null)
         {
            for each(_loc2_ in _loc3_)
            {
               if(this.hasRaceId(_loc2_.raceId))
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      private function hasGotPetInGodAttrLink(param1:PetDictionaryDataItem) : Boolean
      {
         var _loc2_:PetDictionaryDataItem = null;
         _loc2_ = this._raceIdGodAttrMap[param1.raceId];
         if(_loc2_ != null)
         {
            if(this.hasRaceId(_loc2_.raceId))
            {
               return true;
            }
            if(this.hasGotPetInGroupLink(_loc2_))
            {
               return true;
            }
         }
         return false;
      }
      
      private function hasGotPetInMultiFormLink(param1:PetDictionaryDataItem) : Boolean
      {
         var _loc2_:PetDictionaryDataItem = null;
         var _loc3_:Vector.<PetDictionaryDataItem> = null;
         _loc3_ = this._raceIdMultiFormSet[param1.raceId];
         if(_loc3_ != null)
         {
            for each(_loc2_ in _loc3_)
            {
               if(this.hasGotPetI(_loc2_,true))
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      private function hasRaceId(param1:int) : Boolean
      {
         return this._raceIdHavingSet[param1] != null;
      }
      
      public function addRaceIdsToHavingSet(param1:Array) : void
      {
         var _loc2_:int = 0;
         for each(_loc2_ in param1)
         {
            this._raceIdHavingSet[_loc2_] = true;
            this._summaryNum = -1;
         }
         dispatchEventX(Pcv4ModelEvent.RACE_IDS_HAVING_CHANGED);
      }
      
      public function removeRaceIdsFromHavingSet(param1:Array) : void
      {
         var _loc2_:int = 0;
         for each(_loc2_ in param1)
         {
            if(this._raceIdHavingSet[_loc2_] != null)
            {
               delete this._raceIdHavingSet[_loc2_];
               this._summaryNum = -1;
            }
         }
         dispatchEventX(Pcv4ModelEvent.RACE_IDS_HAVING_CHANGED);
      }
      
      public function isHotPet(param1:int) : Boolean
      {
         return this._hotPetRaceIds.indexOf(param1) != -1;
      }
      
      public function hasInited() : Boolean
      {
         return this._inited;
      }
      
      public function getSummaryNum() : int
      {
         var _loc1_:Pcv4Behalf = null;
         if(this._summaryNum < 0)
         {
            this._summaryNum = 0;
            for each(_loc1_ in this._petBehalves)
            {
               if(this.hasGotPetI(_loc1_.dicData))
               {
                  ++this._summaryNum;
               }
            }
         }
         return this._summaryNum;
      }
      
      public function dispose() : void
      {
         this._petDicSvc = null;
         this._changePetSkinSvc = null;
         this._multiFormSvc = null;
         this._dicItems = null;
         this._petBehalves = null;
         this._psychicsBehalves = null;
         this._raceIdEvoMap = null;
         this._raceIdGroupMap = null;
         this._raceIdGodAttrMap = null;
         this._raceIdSkinSet = null;
         this._raceIdMultiFormSet = null;
         this._raceIdHavingSet = null;
         this._hotPetRaceIds = null;
         this._summaryNum = -1;
         this._inited = false;
      }
   }
}

