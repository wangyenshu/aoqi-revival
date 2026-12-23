// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.common.strategy.info.PutPetStrategy_Params;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.multipleformpet.IMultipleFormPetService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataEvent;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   
   use namespace StrategyNameSpace;
   
   public class PutPetStrategy extends DialogStrategy
   {
      
      protected var _petDataService:IPetDataService;
      
      protected var _spContainer:*;
      
      protected var _petBriefInfo:PetBriefInfo;
      
      protected var _clickHelper:ClickHelper;
      
      protected var _params:PutPetStrategy_Params;
      
      protected var _multipleFormPetService:IMultipleFormPetService;
      
      public function PutPetStrategy(param1:PutPetStrategy_Params)
      {
         this._params = param1;
         if(this._params == null)
         {
            this._params = new PutPetStrategy_Params();
         }
         this._petDataService = ServiceContainer.getService(IPetDataService);
         super();
      }
      
      public function get petBriefInfo() : PetBriefInfo
      {
         return this._petBriefInfo;
      }
      
      public function setPetBriefInfoFromOutSide(param1:PetBriefInfo) : void
      {
         this.onPetChoose(param1);
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         this.initComponents();
         this.addListeners();
         this.initClickHelper();
         this.loadService();
      }
      
      override public function dispose() : void
      {
         this.removeListeners();
         if(Boolean(this._clickHelper))
         {
            this._clickHelper.dispose();
         }
         super.dispose();
      }
      
      public function resetPet() : void
      {
         this._petBriefInfo = null;
         this.updateUI();
         this.applyOnPetChangedFun();
      }
      
      protected function initComponents() : void
      {
         setRes.setFrame("mcButton",1);
         this._spContainer = this._params.petContainer != null ? this._params.petContainer : setRes.getChild("spPetContainer");
         this.updateUI();
      }
      
      protected function initClickHelper() : void
      {
         this._clickHelper = new ClickHelper(res);
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regClickFunc("btnPut",this.onClickPutInto);
         this._clickHelper.regClickFunc("btnConfirm",this.onClickConfirm);
      }
      
      protected function addListeners() : void
      {
         this._petDataService.addEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPackSequenceUpdate);
      }
      
      protected function removeListeners() : void
      {
         this._petDataService.removeEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPackSequenceUpdate);
      }
      
      private function loadService() : void
      {
         ProgressFullSprite.show(false,"putPetStrategy_service");
         ServiceContainer.tryGetService(IMultipleFormPetService,function(param1:IMultipleFormPetService, param2:Object):void
         {
            _multipleFormPetService = param1;
            ProgressFullSprite.close("putPetStrategy_service");
         });
      }
      
      protected function onClickConfirm() : void
      {
         if(null == this._petBriefInfo)
         {
            return;
         }
         if(this._params.confirmFunc != null && this._params.confirmFunc.length == 1)
         {
            applyCallback(this._params.confirmFunc,[this._petBriefInfo]);
         }
         else
         {
            applyCallback(this._params.confirmFunc);
         }
      }
      
      protected function onClickPutInto() : void
      {
         var _loc1_:Array = this._params.targetChoosePets;
         _loc1_ = this.checkAddAllMultiFormIds(_loc1_);
         _loc1_ = this.checkAddAllSkinIds(_loc1_);
         var _loc2_:String = this._params.choosePetPanelUrl;
         var _loc3_:String = this._params.choosePetPanelCls;
         if(StringUtil.isNullOrEmpty(_loc2_))
         {
            _loc2_ = "pet/choosepetpanel";
         }
         if(StringUtil.isNullOrEmpty(_loc3_))
         {
            _loc3_ = "mmo.petdataservice.ChoosePetPanel";
         }
         this._petDataService.showChoosePetPanelWithCallback(_loc2_,_loc3_,_loc1_,this.onPetChoose,this.onNoPet,this.filterFunc,false,null,this._params.chooseDomain,this._params.chooseAlignType,this._params.chooseInitFunc);
      }
      
      private function checkAddAllSkinIds(param1:Array) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1 == null || param1.length <= 0 || this._params.needAutoAddSkinRaceId == false)
         {
            return param1;
         }
         var _loc2_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         var _loc3_:Array = param1.concat();
         var _loc4_:int = int(param1.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = int(param1[_loc5_]);
            _loc7_ = _loc2_.getSwitchSkinPetRaceIds(_loc6_);
            if(!(_loc7_ == null || _loc7_.length == 0))
            {
               _loc8_ = 0;
               while(_loc8_ < _loc7_.length)
               {
                  _loc9_ = int(_loc7_[_loc8_]);
                  if(_loc3_.indexOf(_loc9_) < 0)
                  {
                     _loc3_.push(_loc9_);
                  }
                  _loc8_++;
               }
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      private function checkAddAllMultiFormIds(param1:Array) : Array
      {
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         if(param1 == null || param1.length <= 0 || this._params.needAutoAddMultipleFormRaceId == false)
         {
            return param1;
         }
         var _loc2_:Array = param1.concat();
         var _loc3_:int = int(param1.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = int(param1[_loc4_]);
            _loc6_ = this._multipleFormPetService.getSwitchPetRaceIds(_loc5_);
            if(!(_loc6_ == null || _loc6_.length == 0))
            {
               _loc7_ = 0;
               while(_loc7_ < _loc6_.length)
               {
                  _loc8_ = int(_loc6_[_loc7_]);
                  if(_loc2_.indexOf(_loc8_) < 0)
                  {
                     _loc2_.push(_loc8_);
                  }
                  _loc7_++;
               }
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      protected function onPetChoose(param1:PetBriefInfo) : void
      {
         if(param1 == null)
         {
            this.applyOnPetChangedFun();
            return;
         }
         if(param1 == this._petBriefInfo)
         {
            return;
         }
         if(this._params.choosePetAcceptFunc != null && !this._params.choosePetAcceptFunc.apply(null,[param1]))
         {
            return;
         }
         this._petBriefInfo = param1;
         this.updateUI();
         this.applyOnPetChangedFun();
      }
      
      private function applyOnPetChangedFun() : void
      {
         this._params.applyEveryPetChangedFuns(null,[this._petBriefInfo]);
      }
      
      private function filterFunc(param1:PetBriefInfo) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         if(this._params.bTopFilterFuncEffect)
         {
            if(this._params.topFilterFunc != null && !this._params.topFilterFunc.apply(null,[param1]))
            {
               return false;
            }
         }
         if(this._params.filterFunc != null && !this._params.filterFunc.apply(null,[param1]))
         {
            return false;
         }
         return true;
      }
      
      protected function onNoPet() : void
      {
         if(this._params.noPetFuc == null)
         {
            NewDialog.showFailMessage("需要先放入指定精灵哦");
         }
         else
         {
            applyCallback(this._params.noPetFuc);
         }
      }
      
      protected function updateUI() : void
      {
         var _loc1_:GObject = null;
         DisplayUtil.clearContainer(this._spContainer);
         if(this._petBriefInfo != null)
         {
            this.setRes.setFrame("mcButton",2);
            if(this._spContainer is GObject)
            {
               _loc1_ = new GObject(new PetIconContainer(this._petBriefInfo.raceId,this._params.petIconType,this._params.iconWeight,this._params.iconHeight));
               GComponent(this._spContainer).addChild(_loc1_);
            }
            else
            {
               Sprite(this._spContainer).addChild(new PetIconContainer(this._petBriefInfo.raceId,this._params.petIconType,this._params.iconWeight,this._params.iconHeight));
            }
            this.setRes.setVisible("btnConfirm",true);
         }
         else
         {
            this.setRes.setFrame("mcButton",1);
            this.setRes.setVisible("btnConfirm",false);
         }
      }
      
      private function onPackSequenceUpdate(param1:PetDataEvent) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Array = null;
         var _loc4_:PetBriefInfo = null;
         if(this._petBriefInfo != null)
         {
            _loc2_ = false;
            _loc3_ = this._petDataService.getMyPets();
            for each(_loc4_ in _loc3_)
            {
               if(_loc4_ == this._petBriefInfo)
               {
                  _loc2_ = true;
                  break;
               }
            }
            if(!_loc2_)
            {
               this._petBriefInfo = null;
               this.applyOnPetChangedFun();
               this.updateUI();
            }
         }
      }
   }
}

