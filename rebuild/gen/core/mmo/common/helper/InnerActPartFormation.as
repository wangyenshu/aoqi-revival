// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.fairygui.GComponent;
   import flash.display.Sprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.utils.petrace.PetRaceUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.configureformation.ConfigureFormationParams;
   import mmo.interfaces.configureformation.IConfigureFormation;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationBase;
   import mmo.interfaces.formation.FormationImageParams;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.ideal.pet.IIdealPetService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.task.ITaskHelper;
   
   public class InnerActPartFormation
   {
      
      public function InnerActPartFormation()
      {
         super();
      }
      
      private static function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void
      {
         var _loc4_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc4_.lockScreen(param1,param2,param3);
      }
      
      private static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      private static function get petDictionaryDataService() : IPetDictionaryDataService
      {
         return ServiceContainer.getService(IPetDictionaryDataService);
      }
      
      private static function getPetSystemStrengthData(param1:IIdealPetService, param2:int, param3:int = 1) : Object
      {
         if(param1.hasConfig(param2))
         {
            return param1.getFormationPetInfoObject(param2,param3);
         }
         return null;
      }
      
      public static function getFormation(param1:*, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Number = 1, param6:Boolean = true) : void
      {
         var formationContainer:* = param1;
         var teamId:int = param2;
         var iconReversal:Boolean = param3;
         var isOnlyContainer:Boolean = param4;
         var containerScale:Number = param5;
         var isWithTips:Boolean = param6;
         InnerActPartFormation.lockScreen(true);
         ServiceContainer.tryGetService(IConfigureFormation,function(param1:IConfigureFormation, param2:Object):void
         {
            var _loc4_:IFormationService = null;
            var _loc5_:FormationImageParams = null;
            InnerActPartFormation.lockScreen(false);
            var _loc3_:Object = param1.getFormationObjByTeamId(teamId);
            if(formationContainer != null)
            {
               _loc4_ = ServiceContainer.getService(IFormationService);
               _loc5_ = new FormationImageParams();
               _loc5_.container = formationContainer;
               _loc5_.isOnlyContainer = isOnlyContainer;
               _loc5_.containerScale = containerScale;
               _loc5_.formation = FormationBase.create(_loc3_);
               _loc5_.iconReversal = iconReversal;
               _loc5_.isWithTips = isWithTips;
               _loc4_.getFormationImageByParam(_loc5_);
            }
         });
      }
      
      public static function getFormationWithExtHandler(param1:*, param2:Object = null, param3:Boolean = false, param4:Boolean = true, param5:Function = null, param6:Function = null) : void
      {
         var _loc7_:IFormationService = ServiceContainer.getService(IFormationService);
         var _loc8_:FormationImageParams = new FormationImageParams();
         param2 == null && _loc8_.setMyCurFormationId();
         if(param2 != null)
         {
            if(param2 is FormationBase)
            {
               _loc8_.formation = param2 as FormationBase;
            }
            else
            {
               _loc8_.formation = FormationBase.create(param2);
            }
         }
         _loc8_.container = param1;
         _loc8_.iconReversal = !param4;
         _loc8_.needHpGray = param4;
         _loc8_.isClearContainer = true;
         _loc8_.renderHandler = param5;
         _loc8_.clickHandler = param6;
         _loc8_.isOnlyContainer = param3;
         _loc7_.getFormationImageByParam(_loc8_);
      }
      
      public static function getFormationOnFGUI(param1:GComponent, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Number = 1) : void
      {
         var formationContainer:GComponent = param1;
         var teamId:int = param2;
         var iconReversal:Boolean = param3;
         var isOnlyContainer:Boolean = param4;
         var containerScale:Number = param5;
         InnerActPartFormation.lockScreen(true);
         ServiceContainer.tryGetService(IConfigureFormation,function(param1:IConfigureFormation, param2:Object):void
         {
            var _loc4_:IFormationService = null;
            var _loc5_:FormationImageParams = null;
            InnerActPartFormation.lockScreen(false);
            var _loc3_:Object = param1.getFormationObjByTeamId(teamId);
            if(formationContainer != null)
            {
               _loc4_ = ServiceContainer.getService(IFormationService);
               _loc5_ = new FormationImageParams();
               _loc5_.container = formationContainer;
               _loc5_.formation = FormationBase.create(_loc3_);
               if(!isOnlyContainer)
               {
                  _loc5_.heroSkillContainer = formationContainer.getChild("spHeroSkillBar");
               }
               _loc5_.isOnlyContainer = isOnlyContainer;
               _loc5_.containerScale = containerScale;
               _loc5_.iconReversal = iconReversal;
               _loc5_.isClearContainer = true;
               _loc4_.getFormationImageByParam(_loc5_);
            }
         });
      }
      
      public static function isFormationEmpty(param1:Formation) : Boolean
      {
         if(param1 == null)
         {
            return true;
         }
         var _loc2_:Array = param1.ps.split("#");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(int(_loc2_[_loc3_]) > 0)
            {
               return false;
            }
            _loc3_++;
         }
         return true;
      }
      
      public static function checkRentPetOrLafgePetInFormation(param1:Formation = null, param2:Boolean = true) : Boolean
      {
         var _loc5_:FormationPetInfo = null;
         var _loc7_:IFormationService = null;
         if(param1 == null)
         {
            _loc7_ = ServiceContainer.getService(IFormationService);
            param1 = _loc7_.getCurrentFormation();
         }
         var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc4_:Array = param1.getFormationPetArray(true).concat();
         var _loc6_:int = 0;
         while(_loc6_ < _loc4_.length)
         {
            _loc5_ = _loc4_[_loc6_];
            if(Boolean(_loc5_.isRentPet) || Boolean(_loc5_.isBorrowedPet))
            {
               if(param2)
               {
                  NewDialog.showFailMessage("不能上阵租借精灵");
               }
               return true;
            }
            if(_loc3_.getDataItemByRaceId(_loc5_.raceId).isLargePet())
            {
               if(param2)
               {
                  NewDialog.showFailMessage("不能上阵巨人精灵");
               }
               return true;
            }
            _loc6_++;
         }
         return false;
      }
      
      public static function checkGetSealPetInFormation(param1:Array, param2:Formation = null) : Array
      {
         var _loc4_:Array = null;
         var _loc6_:FormationPetInfo = null;
         var _loc8_:IFormationService = null;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         if(param1 == null || param1.length <= 0)
         {
            return [];
         }
         if(param2 == null)
         {
            _loc8_ = ServiceContainer.getService(IFormationService);
            param2 = _loc8_.getCurrentFormation();
         }
         var _loc3_:Array = [];
         var _loc5_:Array = param2.getFormationPetArray(true).concat();
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_.length)
         {
            _loc6_ = _loc5_[_loc7_];
            _loc4_ = PetRaceUtil.getPetOriginalRaceIds(_loc6_.raceId);
            _loc9_ = 0;
            while(_loc9_ < _loc4_.length)
            {
               _loc10_ = int(_loc4_[_loc9_]);
               if(param1.indexOf(_loc10_) >= 0)
               {
                  _loc3_.push(_loc6_.raceId);
                  break;
               }
               _loc9_++;
            }
            _loc7_++;
         }
         return _loc3_;
      }
      
      public static function getFormPetSystemStrength(param1:Formation = null, param2:int = 1) : Formation
      {
         var idealPetService:IIdealPetService;
         var arrayFormationPets:Array;
         var arrayNewPetInfos:Array;
         var i:int;
         var petIndex:int;
         var j:int;
         var pi:FormationPetInfo = null;
         var newPetinfo:FormationPetInfo = null;
         var petObj:Object = null;
         var pet:FormationPetInfo = null;
         var formationSvc:IFormationService = null;
         var carriedObj:Object = null;
         var form:Formation = param1;
         var sysStrengthId:int = param2;
         if(form == null)
         {
            formationSvc = ServiceContainer.getService(IFormationService);
            form = formationSvc.getCurrentFormation();
         }
         form = form.clone();
         idealPetService = ServiceContainer.getService(IIdealPetService);
         arrayFormationPets = form.getFormationPetArray();
         arrayNewPetInfos = [];
         i = 0;
         while(i < arrayFormationPets.length)
         {
            pi = arrayFormationPets[i];
            petObj = getPetSystemStrengthData(idealPetService,pi.raceId,sysStrengthId);
            if(petObj != null)
            {
               petObj.id = pi.id;
               if(pi.carriedId > 0)
               {
                  carriedObj = getPetSystemStrengthData(idealPetService,pi.carriedFormationPetInfo.raceId,sysStrengthId);
                  if(carriedObj != null)
                  {
                     carriedObj.id = pi.carriedFormationPetInfo.id;
                     petObj.cppl = carriedObj;
                  }
                  else
                  {
                     petObj.cppl = pi.carriedFormationPetInfo.toCacheObj();
                  }
               }
               newPetinfo = FormationPetInfo.parseInfo(petObj);
               newPetinfo.summonerId = pi.summonerId;
               newPetinfo.summonerRaceId = pi.summonerRaceId;
               newPetinfo.summonedPetId = pi.summonedPetId;
               arrayNewPetInfos.push(newPetinfo);
            }
            else
            {
               arrayNewPetInfos.push(pi);
            }
            i++;
         }
         petIndex = -1;
         j = 0;
         while(j < arrayNewPetInfos.length)
         {
            pet = arrayNewPetInfos[j];
            if(pet.summonedPetId > 0 && form.getPetSeries().indexOf(pet.summonedPetId) > -1)
            {
               arrayNewPetInfos.forEach(function(param1:FormationPetInfo, param2:int, ... rest):void
               {
                  if(pet.summonedPetId == param1.id)
                  {
                     petIndex = param2;
                  }
               });
               pet.summonedPetFormationPetInfo = arrayNewPetInfos[petIndex];
            }
            j++;
         }
         form.petArray = arrayNewPetInfos;
         return form;
      }
      
      public static function setFormation(param1:Sprite, param2:int, param3:Boolean = false) : void
      {
         var formationContainer:Sprite = param1;
         var teamId:int = param2;
         var iconReversal:Boolean = param3;
         InnerActPartFormation.lockScreen(true);
         ServiceContainer.tryGetService(IConfigureFormation,function(param1:IConfigureFormation, param2:Object):void
         {
            var _loc4_:IFormationService = null;
            var _loc5_:FormationImageParams = null;
            InnerActPartFormation.lockScreen(false);
            var _loc3_:Object = param1.getFormationObjByTeamId(teamId);
            if(formationContainer != null)
            {
               _loc4_ = ServiceContainer.getService(IFormationService);
               _loc5_ = new FormationImageParams();
               _loc5_.container = formationContainer;
               _loc5_.isOnlyContainer = true;
               _loc5_.formation = FormationBase.create(_loc3_);
               _loc5_.iconReversal = iconReversal;
               _loc4_.getFormationImageByParam(_loc5_);
            }
         });
      }
      
      public static function setFormationByConfigTeamId(param1:Sprite, param2:int, param3:Boolean = false, param4:Number = 1, param5:Number = 1, param6:Number = 1, param7:Number = 1, param8:Boolean = false, param9:Boolean = false) : void
      {
         var _loc10_:ConfigureFormationParams = new ConfigureFormationParams();
         _loc10_.teamId = param2;
         _loc10_.iconReversal = param3;
         _loc10_.formationScaleX = param4;
         _loc10_.formationScaleY = param5;
         _loc10_.heroScaleX = param6;
         _loc10_.heroScaleY = param7;
         _loc10_.needHpBar = param9;
         _loc10_.needHpGray = param8;
         setFormationByTeamIdParams(param1,_loc10_);
      }
      
      public static function setFormationByTeamIdParams(param1:Sprite, param2:ConfigureFormationParams) : void
      {
         var container:Sprite = param1;
         var configureFormatinParams:ConfigureFormationParams = param2;
         InnerActPartFormation.lockScreen(true);
         ServiceContainer.tryGetService(IConfigureFormation,function(param1:IConfigureFormation, param2:Object):void
         {
            InnerActPartFormation.lockScreen(false);
            if(Boolean(container))
            {
               param1.addFormationByTeamId(container,configureFormatinParams);
            }
         });
      }
   }
}

