// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.customformation
{
   import com.adobe.utils.StringUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.configureformation.IConfigureFormation;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationBase;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQCustomFormationData implements IAQCustomFormationData
   {
      
      protected var _formationSvc:IFormationService;
      
      protected var _configureFormation:IConfigureFormation;
      
      protected var _petCollection:IPetCollection;
      
      protected var _petDictionayDataSvc:IPetDictionaryDataService;
      
      protected var _curFormationId:int;
      
      protected var _curFormationPlanId:int;
      
      protected var _formationList:Array;
      
      protected var _updateFormationFun:Function;
      
      protected var _cacheFormationKey:String;
      
      protected var _helperPetTeamIds:Array;
      
      protected var _helperPetInfos:Array;
      
      protected var _helperPetOnly:Boolean;
      
      protected var _cacheObj:Object = null;
      
      public function AQCustomFormationData(param1:Function, param2:String, param3:Boolean = false)
      {
         var updateFormationFun:Function = param1;
         var cacheFormationKey:String = param2;
         var helperPetOnly:Boolean = param3;
         this._formationList = [];
         this._helperPetTeamIds = [];
         this._helperPetInfos = [];
         super();
         this._formationSvc = forSvc(IFormationService);
         this._petCollection = forSvc(IPetCollection);
         this._petDictionayDataSvc = forSvc(IPetDictionaryDataService);
         this._updateFormationFun = updateFormationFun;
         this._cacheFormationKey = cacheFormationKey;
         forSvc(IConfigureFormation,function(param1:IConfigureFormation):*
         {
            _configureFormation = param1;
            initFormationList();
         });
         this._helperPetOnly = helperPetOnly;
      }
      
      private function initFormationList() : void
      {
         this._cacheObj = this.readFromLocal();
         this._formationList = this.getInitFormationList();
         this.initCurFormation();
      }
      
      protected function getInitFormationList() : Array
      {
         var myForm:Formation = null;
         var cacheForms:Array = null;
         var studiedFormations:Array = [];
         for each(myForm in this._formationSvc.getMyStudyedFormations())
         {
            studiedFormations.push(myForm.clone());
         }
         cacheForms = [];
         if(this._cacheObj != null)
         {
            cacheForms = this._cacheObj["formationList"].map(function(param1:Object, param2:int, ... rest):*
            {
               return Formation.buildFormationFromCacheObj(param1);
            });
         }
         return cacheForms.length != studiedFormations.length ? studiedFormations : cacheForms;
      }
      
      protected function initCurFormation() : void
      {
         var _loc1_:Formation = null;
         if(this._cacheObj != null && this._cacheObj["curFormationIndicator"] != null)
         {
            this._curFormationId = this._cacheObj["curFormationIndicator"]["id"];
            this._curFormationPlanId = this._cacheObj["curFormationIndicator"]["planId"];
         }
         else
         {
            _loc1_ = this._formationSvc.getCurrentFormation();
            this._curFormationId = _loc1_.id;
            this._curFormationPlanId = _loc1_.planId;
         }
      }
      
      protected function getHelperPetTeamIds() : Array
      {
         return this._helperPetTeamIds;
      }
      
      public function getHelperPetInfos() : Array
      {
         var reuslts:Array = null;
         reuslts = [];
         if(this.getHelperPetTeamIds().length > 0)
         {
            this.getHelperPetTeamIds().forEach(function(param1:int, ... rest):*
            {
               reuslts = reuslts.concat(_configureFormation.getFormationObjByTeamId(param1)["pets"]);
            });
         }
         return reuslts.map(function(param1:Object, ... rest):*
         {
            return FormationPetInfo.parseInfo(param1);
         }).concat(this._helperPetInfos);
      }
      
      public function getPetList() : Array
      {
         var nowHelperPetInfos:* = this.getHelperPetInfos();
         nowHelperPetInfos.forEach(function(param1:FormationPetInfo, ... rest):*
         {
            helperPetInfoPreHandler(param1);
         });
         if(this._helperPetOnly)
         {
            return nowHelperPetInfos;
         }
         return nowHelperPetInfos.concat(FormationBase.getMyPets().concat());
      }
      
      protected function helperPetInfoPreHandler(param1:FormationPetInfo) : void
      {
         param1.curHp = 1;
         param1.battlePower = this._petCollection.getMaxZDL(this._petDictionayDataSvc.getDataItemByRaceId(param1.raceId));
      }
      
      public function set helperPetTeamIds(param1:Array) : void
      {
         this._helperPetTeamIds = param1;
      }
      
      public function set helperPetInfos(param1:Array) : void
      {
         this._helperPetInfos = param1;
      }
      
      public function setCurrentFormation(param1:int, param2:int) : void
      {
         this._curFormationId = param1;
         this._curFormationPlanId = param2;
      }
      
      public function get curFormation() : Formation
      {
         var _loc1_:Formation = this.pickFormation(this._curFormationId,this._curFormationPlanId);
         this.setCurrentFormation(_loc1_.id,_loc1_.planId);
         _loc1_.petArray = this.getPetList();
         FormationBase.fixFormation(_loc1_,this.getPetList(),false,true);
         return _loc1_;
      }
      
      public function get updateFormationFun() : Function
      {
         return this._updateFormationFun;
      }
      
      public function getFormationList(param1:Boolean = false) : Array
      {
         var updated:Boolean = param1;
         if(updated)
         {
            this._formationList.forEach(function(param1:Formation, ... rest):void
            {
               param1.petArray = getPetList();
               FormationBase.fixFormation(param1,getPetList(),false,true);
            });
         }
         return this._formationList;
      }
      
      public function checkIsHelperOnFormation(param1:int) : Boolean
      {
         return this.curFormation.petIsInFormation(param1);
      }
      
      public function checkIsAllHelpersOnFormation() : Boolean
      {
         return this.getHelperPetInfos().every(function(param1:FormationPetInfo, ... rest):Boolean
         {
            return checkIsHelperOnFormation(param1.id);
         });
      }
      
      public function checkFormationIsAllHelpers() : Boolean
      {
         return this.curFormation.petArray.every(function(param1:FormationPetInfo, ... rest):Boolean
         {
            return checkIsHelper(param1.id);
         });
      }
      
      public function checkIsHelper(param1:int) : Boolean
      {
         var helperId:int = param1;
         var tempPetInfos:Array = this.getHelperPetInfos();
         return tempPetInfos.some(function(param1:FormationPetInfo, ... rest):*
         {
            return param1.id == helperId;
         });
      }
      
      protected function pickFormation(param1:int, param2:int) : Formation
      {
         var _loc3_:Formation = null;
         for each(_loc3_ in this._formationList)
         {
            if(_loc3_.id == param1 && _loc3_.planId == param2)
            {
               return _loc3_;
            }
         }
         return this._formationList[0];
      }
      
      public function cacheFormations() : void
      {
         var cacheObj:Object = {
            "curFormationIndicator":{
               "id":this._curFormationId,
               "planId":this._curFormationPlanId
            },
            "formationList":this.getFormationList().map(function(param1:Formation, ... rest):Object
            {
               return param1.toCacheObj();
            })
         };
         if(!StringUtil.isNullOrEmpty(this._cacheFormationKey))
         {
            this.writeToLocal(cacheObj);
         }
      }
      
      protected function readFromLocal() : Object
      {
         return LocalStore.getValue(this._cacheFormationKey,UserInfo.userName);
      }
      
      protected function writeToLocal(param1:Object) : void
      {
         LocalStore.setValue(this._cacheFormationKey,param1,UserInfo.userName);
      }
   }
}

