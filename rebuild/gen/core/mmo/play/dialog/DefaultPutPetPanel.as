// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py (晨火魔球对决, game/newhitbrick of 2015, opens it).
package mmo.play.dialog
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.PutPetParams;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataEvent;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   
   public class DefaultPutPetPanel extends InteractDialogBase
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _petIcon:IPetIcon = ServiceContainer.getService(IPetIcon);
      
      private var _petDataService:IPetDataService = ServiceContainer.getService(IPetDataService);
      
      private var _selectFun:Function;
      
      private var _putPetParams:PutPetParams;
      
      private var _ic:Sprite;
      
      private var _txtName:TextField;
      
      private var _txtLv:TextField;
      
      private var _btnOk:SimpleButton;
      
      private var _mcPut:MovieClip;
      
      private var _txtExp:TextField;
      
      protected var _selectPet:PetBriefInfo;
      
      private var _changeSetId:int;
      
      public function DefaultPutPetPanel(param1:String, param2:String, param3:Function, param4:PutPetParams = null)
      {
         this._selectFun = param3;
         if(param4 != null)
         {
            this._putPetParams = param4;
         }
         super(param1,param2,false);
      }
      
      override protected function beforeAddToStage() : void
      {
         ServiceContainer.tryGetService(IPetDictionaryDataService,function(param1:IPetDictionaryDataService, param2:Object):void
         {
            addToStage();
         });
      }
      
      override protected function addLisenters() : void
      {
         super.addLisenters();
         this._petDataService.addEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPetChange);
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         this._petDataService.removeEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPetChange);
      }
      
      private function onPetChange(param1:PetDataEvent) : void
      {
         if(this._selectPet != null && this._petDataService.getMyPetByPetId(this._selectPet.id) == null)
         {
            this._selectPet = null;
            this.update();
         }
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         this._clickHelper.regClickFunc("btnPut",this.onPut);
         this._clickHelper.regClickFunc("btnOk",this.onOk);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         this._ic = this._res["ic"];
         this._btnOk = this._res["btnOk"];
         this._txtName = this._res["txtName"];
         this._txtLv = this._res["txtLv"];
         this._mcPut = this._res["mcPut"];
         this._txtExp = this._res["txtExp"];
         if(this._txtExp != null)
         {
            this._txtExp.text = this._putPetParams.exp.toString();
         }
         this._interactHelper.challengeInterfacePack(this._res);
         this.update();
      }
      
      public function get res() : MovieClip
      {
         return this._res;
      }
      
      protected function update() : void
      {
         var _loc1_:PetIconContainer = null;
         DisplayUtil.clearContainer(this._ic);
         if(this._selectPet != null)
         {
            _loc1_ = this._petIcon.getPetIcon(this._selectPet.faceId);
            this._ic.addChild(_loc1_);
            if(this._btnOk != null)
            {
               DisplayUtil.clearFilters(this._btnOk);
               TipsManager.getInstance().removeTips(this._btnOk);
               this._btnOk.enabled = true;
            }
            if(this._txtName != null)
            {
               this._txtName.text = this._selectPet.name;
            }
            if(this._txtLv != null)
            {
               this._txtLv.text = this._selectPet.level.toString();
            }
            if(this._mcPut != null)
            {
               this._mcPut.gotoAndStop(2);
            }
         }
         else
         {
            if(this._btnOk != null)
            {
               DisplayUtil.applyGray(this._btnOk);
               TipsManager.getInstance().addTips(this._btnOk,"请先放入精灵");
               this._btnOk.enabled = false;
            }
            if(this._txtName != null)
            {
               this._txtName.text = "";
            }
            if(this._txtLv != null)
            {
               this._txtLv.text = "";
            }
            if(this._mcPut != null)
            {
               this._mcPut.gotoAndStop(1);
            }
         }
      }
      
      override protected function removeFromStage() : void
      {
         super.removeFromStage();
      }
      
      private function onPut() : void
      {
         if(Boolean(this._putPetParams))
         {
            this._petDataService.showChoosePetDefaultPanel(this._putPetParams.pets,this.afterChoose,this._putPetParams.noPetFun,this.getFilterFun());
         }
         else
         {
            this._petDataService.showChoosePetDefaultPanel(null,this.afterChoose,null,this.getFilterFun());
         }
      }
      
      private function getFilterFun() : Function
      {
         if(this._putPetParams != null && this._putPetParams.filterFun != null)
         {
            return this._putPetParams.filterFun;
         }
         return this.defaultFilterFun;
      }
      
      protected function defaultFilterFun(param1:PetBriefInfo) : Boolean
      {
         return param1.level < param1.dictData.maxLevel;
      }
      
      protected function afterChoose(param1:PetBriefInfo) : void
      {
         this._selectPet = param1;
         this.update();
      }
      
      private function onOk() : void
      {
         if(this._btnOk != null && this._btnOk.enabled == false)
         {
            return;
         }
         this.close();
         this._selectFun.apply(null,[this._selectPet]);
      }
      
      override public function show(param1:Boolean = true, param2:int = -1) : void
      {
         super.show(param1,AlignType.MIDDLE_CENTER);
      }
   }
}

