// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.pet
{
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.play.dialog.InteractUtil;
   
   public class ActPetPrize
   {
      
      public static const PET_NULL:int = 3;
      
      public static const PET_OPEN:int = 2;
      
      public static const PET_GAIN:int = 1;
      
      public static const PET_AS_ITEM:int = 0;
      
      private static const PET_TYPE_ITEM:int = 0;
      
      private static const PET_TYPE_SKIN:int = 1;
      
      private static const PET_TYPE_COMMON:int = 2;
      
      private var _raceId:int;
      
      private var _petState:ActPetPrizeState;
      
      private var _turnState:int;
      
      private var _type:int;
      
      private var _petDataSvc:IPetDataService = ServiceContainer.getService(IPetDataService);
      
      private var _petDictDataSvc:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
      
      public function ActPetPrize(param1:int, param2:int = 1)
      {
         super();
         this._petState = new ActPetPrizeState();
         this._raceId = param1;
         this._type = param2 == PET_AS_ITEM ? PET_TYPE_ITEM : (Boolean(this.dictDataItem) && Boolean(this.dictDataItem.isSkin()) ? PET_TYPE_SKIN : PET_TYPE_COMMON);
         this._turnState = param2 == PET_AS_ITEM ? PET_NULL : param2;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get dictDataItem() : PetDictionaryDataItem
      {
         return this._petDictDataSvc.getDataItemByRaceId(this._raceId);
      }
      
      public function get name() : String
      {
         return Boolean(this.dictDataItem) ? this.dictDataItem.orgName : this.raceId + "未配置";
      }
      
      internal function get petState() : ActPetPrizeState
      {
         return this._petState;
      }
      
      internal function set petState(param1:ActPetPrizeState) : void
      {
         this._petState = param1;
      }
      
      public function get state() : int
      {
         if(this._petState.isGain)
         {
            return PET_GAIN;
         }
         if(this._petState.isOpen)
         {
            return PET_OPEN;
         }
         return PET_NULL;
      }
      
      public function get isCommonPet() : Boolean
      {
         return this._type == PET_TYPE_COMMON;
      }
      
      public function get isSkin() : Boolean
      {
         return this._type == PET_TYPE_SKIN;
      }
      
      public function get isItem() : Boolean
      {
         return this._type == PET_TYPE_ITEM;
      }
      
      public function isPetGainType() : Boolean
      {
         return this._turnState == PET_GAIN;
      }
      
      public function isPetOpenType() : Boolean
      {
         return this._turnState == PET_OPEN;
      }
      
      public function get typeDes() : String
      {
         return this.isSkin ? "皮肤" : "神宠";
      }
      
      public function get isOpen() : Boolean
      {
         return this._petState.isOpen;
      }
      
      public function get isGain() : Boolean
      {
         if(this.isSkin)
         {
            return this.isOpen;
         }
         return this._petState.isGain;
      }
      
      public function get justOpen() : Boolean
      {
         return this.isCommonPet && this._petState.justOpen;
      }
      
      public function setStateByParams(param1:Boolean, param2:Boolean) : void
      {
         if(this._turnState == PET_NULL)
         {
            return;
         }
         this._petState.setOpen(param1);
         this._petState.setGain(param2 || this.isSkin && this._petState.isOpen);
      }
      
      public function setStateBySAParams(param1:Object) : void
      {
         if(this.isSkin)
         {
            this.setStateByParams(param1["so"],param1["sg"]);
         }
         else if(this.isCommonPet)
         {
            this.setStateByParams(param1["po"],param1["pg"]);
         }
      }
      
      public function markTurnState() : void
      {
         if(this._turnState == PET_OPEN)
         {
            this._petState.setOpen(true);
         }
         if(this._turnState == PET_GAIN)
         {
            this._petState.setGain(true);
         }
      }
      
      public function setGain() : void
      {
         this._petState.setGain(true);
      }
      
      public function applyOpen(param1:Function) : void
      {
         var skinSvc:IChangePetSkinService = null;
         var succCallback:Function = param1;
         if(this.isCommonPet)
         {
            if(this._petState.isGain)
            {
               return;
            }
            this._petDataSvc.showPetEvoPanelByRaceId(this._raceId,function():void
            {
               setGain();
               InteractUtil.applyCallback(succCallback);
            });
         }
         else if(this.isSkin)
         {
            skinSvc = ServiceContainer.getService(IChangePetSkinService);
            skinSvc.showSkinSharePanel(this._raceId,null,succCallback);
         }
      }
      
      public function showInfoOrEffect(param1:Function = null) : void
      {
         var _loc2_:IChangePetSkinService = null;
         if(this.isSkin)
         {
            _loc2_ = ServiceContainer.getService(IChangePetSkinService);
            _loc2_.viewEffectByRaceId(this._raceId,param1);
         }
         else
         {
            this._petDataSvc.showPetInfoPanelByRaceId(this._raceId);
         }
      }
      
      public function addViewTips(param1:*) : void
      {
         var _loc2_:IChangePetSkinService = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         if(param1 == null)
         {
            return;
         }
         TipsManager.getInstance().removeTips(param1);
         if(this.isSkin)
         {
            _loc2_ = ServiceContainer.getService(IChangePetSkinService);
            _loc3_ = _loc2_.getSuitableRaceIdBySkinId(this.raceId).sort(Array.NUMERIC);
            _loc4_ = [];
            for each(_loc5_ in _loc3_)
            {
               _loc6_ = this._petDictDataSvc.getDataItemByRaceId(_loc5_).orgName;
               if(_loc4_.indexOf(_loc6_) == -1)
               {
                  _loc4_.push(_loc6_);
               }
            }
            TipsManager.getInstance().addComplexTips(param1,this.name,"皮肤特效\n适用于:\n-" + _loc4_.join("\n-"));
         }
         else
         {
            TipsManager.getInstance().addComplexTips(param1,this.name,"精灵解析");
         }
      }
      
      public function gotoGet() : void
      {
         IPetCollection(ServiceContainer.getService(IPetCollection)).goToGetPet(this._raceId);
      }
      
      public function getRequirePetName(param1:Boolean = false) : String
      {
         var _loc2_:int = int(this._petDataSvc.getPetEvoRequiredRace(this._raceId));
         if(_loc2_ == -1)
         {
            return "";
         }
         if(param1)
         {
            return "需放入" + this._petDictDataSvc.getDataItemByRaceId(_loc2_).orgName;
         }
         return this._petDictDataSvc.getDataItemByRaceId(_loc2_).orgName;
      }
      
      public function showStrengthenComboPanel() : void
      {
         ServiceContainer.tryGetService(IStrengthenComboService,function(param1:IStrengthenComboService, ... rest):void
         {
            param1.showPanelCombo(_raceId.toString());
         });
      }
      
      public function toString() : String
      {
         if(this.isSkin)
         {
            return "PetSkin:" + this._raceId;
         }
         if(this.isItem)
         {
            return "PetItem:" + this._raceId;
         }
         if(this._turnState == PET_OPEN)
         {
            return "PetOpen:" + this._raceId;
         }
         return "PetGain:" + this._raceId;
      }
   }
}

