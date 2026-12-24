// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.aoqiguide.ui.PanelBase;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.SummonDefine;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   
   public class RecommandCallMaster extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.CallMasterDetail";
      
      private var _petItemInfo:PetDictionaryDataItem;
      
      private var _summondArr:Array = [];
      
      private var _curDisplayLeftIndex:int;
      
      private var _selectSummon:int = -1;
      
      private var _petIconSvc:IPetIcon = ServiceContainer.getService(IPetIcon);
      
      private var _petDicSvc:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
      
      public function RecommandCallMaster(param1:int)
      {
         super(this.CLS_NAME);
         this._petItemInfo = this._petDicSvc.getDataItemByRaceId(param1);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         panel["txtPetName"].text = this._petItemInfo.orgName;
         panel["txtContext"].text = this._petItemInfo.birthPlace;
         this.loadIcon();
         regClickListener("btnGo",this.onGo);
         regRegexListener("btnClickPet_[0-9]",this.onClickPet);
         regClickListener("btnL",this.onClickLeft);
         regClickListener("btnR",this.onClickRight);
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):*
         {
            ProgressFullSprite.close();
            _summondArr = param1.getSummonedPetDefineArray(_petItemInfo.raceId);
            filter(_summondArr);
            _curDisplayLeftIndex = 0;
            setSummonPet();
         });
      }
      
      private function filter(param1:Array) : void
      {
         var _loc3_:SummonDefine = null;
         var _loc2_:* = int(param1.length - 1);
         while(_loc2_ >= 0)
         {
            _loc3_ = param1[_loc2_];
            if(!_loc3_.isShow)
            {
               param1.splice(_loc2_,1);
            }
            _loc2_--;
         }
      }
      
      private function onClickLeft() : void
      {
         if(this._curDisplayLeftIndex == 0)
         {
            return;
         }
         --this._curDisplayLeftIndex;
         this.setSummonPet();
      }
      
      private function onClickRight() : void
      {
         if(this._curDisplayLeftIndex >= this._summondArr.length - 4)
         {
            return;
         }
         ++this._curDisplayLeftIndex;
         this.setSummonPet();
      }
      
      private function refreshMcBtnLR() : void
      {
         var _loc1_:int = this._curDisplayLeftIndex == 0 ? 2 : 1;
         MovieClip(panel["mcBtnL"]).gotoAndStop(_loc1_);
         _loc1_ = this._curDisplayLeftIndex >= this._summondArr.length - 4 ? 2 : 1;
         MovieClip(panel["mcBtnR"]).gotoAndStop(_loc1_);
      }
      
      private function onClickPet(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         if(_loc2_ == this._selectSummon)
         {
            return;
         }
         this._selectSummon = _loc2_;
         this.updateInfo();
      }
      
      private function updateInfo() : void
      {
         if(this._selectSummon == -1)
         {
            return;
         }
         var _loc1_:SimpleButton = panel["btnGo"];
         TipsManager.getInstance().removeTips(_loc1_);
         var _loc2_:SummonDefine = this._summondArr[this.getSummonArrIdByResId(this._selectSummon)];
         var _loc3_:PetDictionaryDataItem = this._petDicSvc.getDataItemByRaceId(_loc2_.summonedPetRaceId);
         if(_loc3_.sendPlace.length <= 0)
         {
            TipsManager.getInstance().addTips(_loc1_,"已绝版");
            DisplayUtil.applyGray(_loc1_);
         }
         else
         {
            DisplayUtil.clearFilters(_loc1_);
         }
         TextField(panel["txtEffect"]).htmlText = _loc2_.skillDescription;
         panel["txtContext"].text = _loc3_.birthPlace;
         panel["txtSummon"].text = this._petItemInfo.orgName + "召唤" + _loc3_.orgName;
      }
      
      private function setSummonPet() : void
      {
         var _loc2_:TextField = null;
         var _loc3_:Sprite = null;
         var _loc4_:int = 0;
         var _loc5_:SummonDefine = null;
         var _loc6_:PetDictionaryDataItem = null;
         var _loc7_:PetIconContainer = null;
         var _loc1_:int = 0;
         while(_loc1_ < 4)
         {
            _loc2_ = panel["txtPetName" + _loc1_];
            _loc3_ = panel["container" + _loc1_];
            DisplayUtil.clearContainer(_loc3_);
            _loc4_ = this._curDisplayLeftIndex + _loc1_;
            if(_loc4_ < this._summondArr.length)
            {
               _loc5_ = this._summondArr[_loc4_];
               _loc6_ = this._petDicSvc.getDataItemByRaceId(_loc5_.summonedPetRaceId);
               _loc2_.text = _loc6_.orgName;
               _loc7_ = this._petIconSvc.getPetIcon(_loc6_.raceId,PetIconType.FANG);
               _loc3_.addChild(_loc7_);
               _loc7_.name = "btnClickPet_" + _loc1_;
               _loc7_.buttonMode = true;
               _loc7_.mouseChildren = false;
               _loc7_.scaleX = 1.2;
               _loc7_.scaleY = 1.2;
            }
            else
            {
               _loc2_.text = "";
               DisplayUtil.clearContainer(_loc3_);
            }
            _loc1_++;
         }
         this.resetSelectSummonId();
         this.updateInfo();
         this.refreshMcBtnLR();
      }
      
      private function resetSelectSummonId() : void
      {
         if(this._summondArr.length > 0)
         {
            this._selectSummon = 0;
         }
      }
      
      private function getSummonArrIdByResId(param1:int) : int
      {
         return param1 + this._curDisplayLeftIndex;
      }
      
      private function loadIcon() : void
      {
         var _loc1_:PetIconContainer = this._petIconSvc.getPetIcon(this._petItemInfo.raceId);
         var _loc2_:Sprite = panel["container"] as Sprite;
         DisplayUtil.clearContainer(_loc2_);
         _loc2_.addChild(_loc1_);
      }
      
      private function onGo() : void
      {
         if(this._selectSummon == -1)
         {
            return;
         }
         var _loc1_:SummonDefine = this._summondArr[this.getSummonArrIdByResId(this._selectSummon)];
         var _loc2_:PetDictionaryDataItem = this._petDicSvc.getDataItemByRaceId(_loc1_.summonedPetRaceId);
         if(_loc2_.sendPlace.length <= 0)
         {
            return;
         }
         dismiss();
         var _loc3_:IPetCollection = ServiceContainer.getService(IPetCollection);
         _loc3_.goToGetPet(_loc2_.raceId);
      }
   }
}

