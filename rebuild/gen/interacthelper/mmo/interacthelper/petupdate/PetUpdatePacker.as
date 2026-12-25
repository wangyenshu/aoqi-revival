// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petupdate
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.interacthelper.update.PetUpdateInfo;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataEvent;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.play.commoncomponent.PetBallNew;
   import mmo.play.dialog.InteractUtil;
   
   public class PetUpdatePacker
   {
      
      protected var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      protected var _petDataService:IPetDataService = ServiceContainer.getService(IPetDataService);
      
      protected var _res:MovieClip;
      
      protected var _clickHelper:ClickHelper;
      
      protected var _petUpdateInfo:PetUpdateInfo;
      
      protected var _checkingPetId:int;
      
      public function PetUpdatePacker(param1:MovieClip)
      {
         super();
         this._res = param1;
         this._interactHelper.challengeInterfacePack(param1);
         this.handleInitClickHelper();
         this.addLisenters();
      }
      
      public function setUpdateInfo(param1:PetUpdateInfo) : void
      {
         this._petUpdateInfo = param1;
         this.updateComponents();
      }
      
      private function updateComponents() : void
      {
         var _loc2_:int = 0;
         if(this._petUpdateInfo.initPetId > 0 && !InteractUtil.hasPetInBag(this._petUpdateInfo.initPetId))
         {
            this._petUpdateInfo.setInitPetId(-1);
         }
         var _loc1_:Boolean = this._petUpdateInfo.initPetId < 0 ? false : true;
         this.updateBtnDefaultUpdate(_loc1_);
         this.handleUpdateChoosePetInfo();
         if(this._res.totalFrames > 1)
         {
            _loc2_ = _loc1_ ? 2 : 1;
            this._res.gotoAndStop(_loc2_);
         }
         this.updateChoosePetIcon();
      }
      
      private function updateBtnDefaultUpdate(param1:Boolean) : void
      {
         var _loc2_:SimpleButton = this._res["btnDefaultUpdate"];
         if(param1)
         {
            if(_loc2_ != null)
            {
               this._interactHelper.clearFiltersWithTips(_loc2_);
            }
         }
         else if(_loc2_ != null)
         {
            this._interactHelper.applyGrayWithTips(_loc2_,this._petUpdateInfo.Tips_DefaultUpdate_Gray);
         }
      }
      
      private function updateChoosePetIcon() : void
      {
         var _loc4_:Sprite = null;
         var _loc5_:PetBallNew = null;
         var _loc1_:PetBriefInfo = this._petDataService.getPetByPetId(this._petUpdateInfo.initPetId);
         var _loc2_:Sprite = this._res["spPetContainer"];
         DisplayUtil.clearContainer(_loc2_);
         if(_loc1_ != null && _loc2_ != null)
         {
            _loc4_ = new PetIconContainer(_loc1_.faceId,PetIconType.LARGE,this._petUpdateInfo.weight,this._petUpdateInfo.height);
            _loc2_.addChild(_loc4_);
         }
         var _loc3_:MovieClip = this._res["spPetBall"];
         if(_loc3_ != null)
         {
            _loc5_ = new PetBallNew(_loc3_);
            _loc5_.selected;
            _loc5_.setInfo(_loc1_);
         }
      }
      
      private function handleUpdateChoosePetInfo() : void
      {
         InteractUtil.applyCallback(this._petUpdateInfo.refreshPetInfoFunc,[this._petUpdateInfo.initPetId]);
         this.updateChoosePetInfo();
      }
      
      protected function updateChoosePetInfo() : void
      {
      }
      
      private function handleInitClickHelper() : void
      {
         this._clickHelper = new ClickHelper(this._res);
         this._clickHelper.setStateButtonEnbale(false);
         this._clickHelper.regClickFunc("btnPutPet",this.onChoosePetClick);
         this._clickHelper.regClickFunc("btnChoosePet",this.onChoosePetClick);
         this._clickHelper.regClickFunc("btnDefaultUpdate",function():*
         {
            InteractUtil.applyCallback(_petUpdateInfo.updateFun,[_petUpdateInfo.initPetId]);
         });
         this.clickHelperExtInit();
      }
      
      protected function clickHelperExtInit() : void
      {
      }
      
      private function onPetChoose(param1:PetDataEvent) : void
      {
         if(param1.param.petId == -1)
         {
            return;
         }
         if(param1.param.petId == this._petUpdateInfo.initPetId)
         {
            return;
         }
         this._checkingPetId = param1.param.petId;
         var _loc2_:Function = this._petUpdateInfo.beginChoosePetCheckFunc;
         if(_loc2_ != null)
         {
            InteractUtil.applyCallback(_loc2_,[this._checkingPetId,this.updatePetChoose]);
         }
         else
         {
            this.updatePetChoose();
         }
      }
      
      protected function updatePetChoose() : void
      {
         this._petUpdateInfo.setInitPetId(this._checkingPetId);
         this.updateComponents();
      }
      
      private function onChoosePetClick() : void
      {
         if(Boolean(this._petUpdateInfo.isCheckAnti) && Boolean(this._interactHelper.isVeryTiredWithTips()))
         {
            return;
         }
         var _loc1_:Function = this._petUpdateInfo.preChoosePetCheckFunc;
         if(_loc1_ != null)
         {
            InteractUtil.applyCallback(_loc1_,[this.showChoosePetPanel]);
         }
         else
         {
            this.showChoosePetPanel();
         }
      }
      
      private function showChoosePetPanel() : void
      {
         if(this._petUpdateInfo.choosePanle_type == PetUpdateInfo.ChoosePanel_Default)
         {
            this._petDataService.showChoosePetPanel(this._petUpdateInfo.choosePanle_url,this._petUpdateInfo.choosePanle_clsName,this._petUpdateInfo.choosePanle_raceIds2Show,this._petUpdateInfo.choosePanle_isAddInfoTips,this._petUpdateInfo.extParams);
         }
         else
         {
            this._petDataService.showChoosePetPanelWithFilter(this._petUpdateInfo.choosePanle_url,this._petUpdateInfo.choosePanle_clsName,this._petUpdateInfo.choosePanle_isAddInfoTips,this._petUpdateInfo.choosePanle_filterFun);
         }
      }
      
      private function addLisenters() : void
      {
         this._res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         ModalDialogManager.getInstance().addEventListener(PanelEvent.WINDOW_ACTIVATED,this.onWindowMoveBack);
         this._petDataService.addEventListener(PetDataEvent.PET_CHOOSE,this.onPetChoose);
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.removeLisenters();
         this.dispose();
      }
      
      private function removeLisenters() : void
      {
         this._res.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         ModalDialogManager.getInstance().removeEventListener(PanelEvent.WINDOW_ACTIVATED,this.onWindowMoveBack);
         this._petDataService.removeEventListener(PetDataEvent.PET_CHOOSE,this.onPetChoose);
      }
      
      private function onWindowMoveBack(param1:PanelEvent) : void
      {
         this.updateComponents();
      }
      
      protected function dispose() : void
      {
      }
   }
}

