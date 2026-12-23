// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.common.strategy.info.StargodNewStrategy_Params;
   import mmo.common.dialog.common.strategy.panel.SelectStargodItemPanel;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.ideal.pet.IIdealPetService;
   import mmo.interfaces.ideal.pet.IdealHypotheticalPet;
   import mmo.interfaces.ideal.pet.IdealPetEraTemplate;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataEvent;
   import mmo.interfaces.pet.data.PetStarGod;
   import mmo.interfaces.pet.data.PetStarGodSlot;
   import mmo.interfaces.stargod.IStarGodService;
   
   public class StargodNew_PutPetStrategy extends PutPetStrategy
   {
      
      private var _stargodSvc:IStarGodService = ServiceContainer.getService(IStarGodService);
      
      private var _starItemSvc:IStarGodItemService = ServiceContainer.getService(IStarGodItemService);
      
      private var _idealSvc:IIdealPetService = ServiceContainer.getService(IIdealPetService);
      
      private var _strategyParams:StargodNewStrategy_Params;
      
      private var _mcStars:*;
      
      private var _changeList:Array;
      
      public function StargodNew_PutPetStrategy(param1:StargodNewStrategy_Params)
      {
         super(param1);
         this._strategyParams = param1;
      }
      
      public function get changeList() : Array
      {
         return this._changeList;
      }
      
      public function getSlotId(param1:Object) : int
      {
         return param1["id"];
      }
      
      public function getStargodSlot(param1:Object) : PetStarGodSlot
      {
         return param1["slot"];
      }
      
      public function get savedCopy() : Vector.<PetStarGodSlot>
      {
         if(petBriefInfo == null)
         {
            return null;
         }
         if(this._strategyParams.equipAllRecommend)
         {
            if(this._strategyParams.recommendKeepRed)
            {
               return this.allMaxGoldKeepRedList();
            }
            return this.recStargodList();
         }
         if(this._strategyParams.equipAllRecommendRed)
         {
            return this.allMaxRedList();
         }
         return petBriefInfo.starGod.slots;
      }
      
      public function get currentCopy() : Vector.<PetStarGodSlot>
      {
         var _loc1_:Vector.<PetStarGodSlot> = new Vector.<PetStarGodSlot>();
         var _loc2_:int = 0;
         while(_loc2_ < this.savedCopy.length)
         {
            _loc1_.push(this.findStargod(_loc2_));
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function changeStargodCustomize(param1:int, param2:PetStarGodSlot) : void
      {
         this.onChoose(param1,param2.defineId);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this._mcStars = this.setRes.hasChild("mcStars") ? this.setRes.getChild("mcStars") : res;
         this.updateStargod();
         this.onPetChoose(null);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFuncWithTarget("btnEquip",this.onClickChange);
         _clickHelper.regClickFuncWithTarget("btnEquipNew",this.onClickChange);
         _clickHelper.regClickFuncWithTarget("btnReplace",this.onClickChange);
         _clickHelper.regClickFuncWithTarget("btnChange",this.onClickChangeBrief);
      }
      
      override protected function onPetChoose(param1:PetBriefInfo) : void
      {
         super.onPetChoose(param1);
         if(this.checkFullGold())
         {
            resetPet();
            this.updateStargod();
            return;
         }
         if(this.checkNotAllSlots())
         {
            resetPet();
            this.updateStargod();
            return;
         }
         if((this._strategyParams.equipAllRecommend || this._strategyParams.equipAllRecommendRed) && param1 != null)
         {
            this._strategyParams.changeCount = param1.starGod.slots.length;
         }
         this._changeList = [];
         this.updateStargod();
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         this._petDataService.addEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPackSequenceUpdate);
         this._petDataService.addEventListener(PetDataEvent.PET_PROPERTY_CHANDE,this.onPackSequenceUpdate);
      }
      
      override protected function removeListeners() : void
      {
         super.removeListeners();
         this._petDataService.removeEventListener(PetDataEvent.PACK_SEQUENCE_UPDATE,this.onPackSequenceUpdate);
         this._petDataService.removeEventListener(PetDataEvent.PET_PROPERTY_CHANDE,this.onPackSequenceUpdate);
      }
      
      private function updateStargod() : void
      {
         this.setRecPart();
         this.setPetPart();
         this.setCustomizePart();
      }
      
      private function setRecPart() : void
      {
         var _loc5_:Sprite = null;
         var _loc6_:GObject = null;
         var _loc7_:* = undefined;
         var _loc1_:* = this.setRes.getChild("mcRecommendCon");
         if(_loc1_ != null)
         {
            DisplayUtil.clearContainer(_loc1_);
            if(_petBriefInfo == null)
            {
               return;
            }
            _loc5_ = this._stargodSvc.getRecommendStargodByStarIds(this.recStargodListToId(this._strategyParams.recShownRed));
            _loc5_.scaleX = this._strategyParams.recScale;
            _loc5_.scaleY = this._strategyParams.recScale;
            if(_loc1_ is GObject)
            {
               _loc6_ = new GObject(_loc5_);
               GComponent(_loc1_).addChild(_loc6_);
            }
            else
            {
               Sprite(_loc1_).addChild(_loc5_);
            }
         }
         var _loc2_:* = this.setRes.getChild("mcRecommend");
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:Array = _petBriefInfo == null ? [] : this.recStargodListToId(this._strategyParams.recShownRed);
         var _loc4_:int = 0;
         while(_loc4_ < this._strategyParams.maxSlotsCount)
         {
            _loc7_ = this.setRes.getChild([_loc2_,"spSlot_" + _loc4_]);
            if(_loc7_ != null)
            {
               if(_loc4_ >= _loc3_.length)
               {
                  this.setRes.setVisible(_loc7_,false);
               }
               else
               {
                  this.setRes.setVisible(_loc7_,true);
                  this.setStargodItemIcon(this.setRes.getChild([_loc7_,"container"]),_loc3_[_loc4_],this._strategyParams.recScale);
               }
            }
            _loc4_++;
         }
      }
      
      private function setPetPart() : void
      {
         var _loc3_:* = undefined;
         var _loc4_:PetStarGodSlot = null;
         var _loc1_:int = this._strategyParams.defaultSlotsCount;
         if(_petBriefInfo != null)
         {
            _loc1_ = int(_petBriefInfo.starGod.find().length);
            if(this._strategyParams.jumpFrameIgnoreChangeable)
            {
               _loc1_ -= _petBriefInfo.starGod.filter(PetStarGod.FT_CHANGEABLE).find().length;
            }
         }
         this.initStarsFrame(_loc1_);
         var _loc2_:int = 0;
         while(_loc2_ < this._strategyParams.maxSlotsCount)
         {
            _loc3_ = this.setRes.getChild([this._mcStars,"spSlot_" + _loc2_]);
            if(_loc3_ != null)
            {
               if(_loc2_ >= _loc1_)
               {
                  this.setRes.setVisible(_loc3_,false);
               }
               else
               {
                  this.setRes.setVisible(_loc3_,!this._strategyParams.hideSlotsIfNoPet || _petBriefInfo != null);
                  _loc4_ = this.findStargod(_loc2_);
                  this.setStargodIcon(this.setRes.getChild([_loc3_,"container"]),_loc4_,this._strategyParams.iconScale,_loc2_);
                  this.setChangeButton(this.setRes.getChild([_loc3_,"mcChange"]),_loc4_);
                  this.setChangeButton(this.setRes.getChild([_loc3_,"btnChange"]),_loc4_);
               }
            }
            _loc2_++;
         }
      }
      
      private function initStarsFrame(param1:int) : void
      {
         var _loc3_:Controller = null;
         if(this._mcStars == res)
         {
            return;
         }
         var _loc2_:int = -1;
         if(this._mcStars is MovieClip)
         {
            _loc2_ = this.findFrameByName(this._mcStars,"frame" + param1);
         }
         else if(this._mcStars is GComponent)
         {
            _loc3_ = GComponent(this._mcStars).getController("vs");
            _loc2_ = param1;
         }
         if(_loc2_ != -1)
         {
            this.setRes.setFrame(this._mcStars,_loc2_);
         }
         else
         {
            this.setRes.setFrame(this._mcStars,1);
         }
      }
      
      private function setCustomizePart() : void
      {
         var _loc3_:* = undefined;
         var _loc4_:PetStarGodSlot = null;
         var _loc1_:* = this.setRes.getChild("spCustomize");
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._strategyParams.maxSlotsCount)
         {
            _loc3_ = this.setRes.getChild([_loc1_,"spSlot_" + _loc2_]);
            if(_loc3_ != null)
            {
               this.setRes.setVisible(_loc3_,true);
               _loc4_ = this.findCustomizeStar(_loc2_);
               if(_loc4_ == null)
               {
                  this.setRes.setVisible(_loc3_,false);
               }
               else
               {
                  this.setRes.setVisible(_loc3_,true);
                  this.setStargodIcon(this.setRes.getChild([_loc3_,"container"]),_loc4_,this._strategyParams.customizeScale);
               }
            }
            _loc2_++;
         }
      }
      
      private function findCustomizeStar(param1:int) : PetStarGodSlot
      {
         if(_petBriefInfo == null)
         {
            return null;
         }
         if(this._strategyParams.dynamicCustomizeFunc == null)
         {
            return this._strategyParams.customizeShownStargods[param1];
         }
         var _loc2_:int = this.findDynamic(param1);
         if(_loc2_ <= 0)
         {
            return null;
         }
         return PetStarGodSlot.valuesOf(_loc2_ + ":" + this._strategyParams.standByStargodLevel)[0];
      }
      
      private function findDynamic(param1:int) : int
      {
         if(this._strategyParams.dynamicCustomizeFunc.length == 2)
         {
            return this._strategyParams.dynamicCustomizeFunc.apply(this,[_petBriefInfo,param1]);
         }
         var _loc2_:Array = this._strategyParams.dynamicCustomizeFunc.apply(this,[_petBriefInfo]);
         if(_loc2_ == null || param1 >= _loc2_.length)
         {
            return 0;
         }
         return _loc2_[param1];
      }
      
      private function findFrameByName(param1:MovieClip, param2:String) : int
      {
         var _loc5_:FrameLabel = null;
         var _loc3_:Array = param1.currentLabels;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_.name == param2)
            {
               return _loc5_.frame;
            }
            _loc4_++;
         }
         return -1;
      }
      
      private function findStargod(param1:int) : PetStarGodSlot
      {
         if(_petBriefInfo == null)
         {
            return null;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._changeList.length)
         {
            if(param1 == this.getSlotId(this._changeList[_loc2_]))
            {
               return this.getStargodSlot(this._changeList[_loc2_]);
            }
            _loc2_++;
         }
         return this.savedCopy[param1];
      }
      
      private function setStargodIcon(param1:*, param2:PetStarGodSlot = null, param3:Number = 1, param4:int = 0) : void
      {
         DisplayUtil.clearContainer(param1);
         TipsManager.getInstance().removeTips(param1);
         if(param2 == null)
         {
            return;
         }
         if(param1 is GObject)
         {
            GComponent(param1).addChild(this._stargodSvc.getStarGodG(param2.toString(),param4,true,_petBriefInfo.raceId));
         }
         else
         {
            Sprite(param1).addChild(this._stargodSvc.getStarGod(param2.toString(),param4,true,_petBriefInfo.raceId));
         }
         this.setRes.setScale(param1,param3,param3);
      }
      
      private function setStargodItemIcon(param1:*, param2:int = -1, param3:Number = 1) : void
      {
         DisplayUtil.clearContainer(param1);
         TipsManager.getInstance().removeTips(param1);
         if(param2 <= 0)
         {
            return;
         }
         if(param1 is GObject)
         {
            GComponent(param1).addChild(this._stargodSvc.getStargodByIdG(param2));
         }
         else
         {
            Sprite(param1).addChild(this._stargodSvc.getStargodById(param2));
         }
         this.setRes.setScale(param1,param3,param3);
      }
      
      private function setChangeButton(param1:*, param2:PetStarGodSlot = null) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this._strategyParams.absorbMode)
         {
            this.setRes.setVisible(param1,param2 != null && Boolean(param2.isAvailable()) && !param2.isMaxLevel);
         }
         else if(this._strategyParams.forbiddenReplace)
         {
            this.setRes.setFrame(param1,1).setVisible(param1,false);
         }
         else if(param2 == null || param2.state == PetStarGodSlot.SS_DISABLE)
         {
            this.setRes.setFrame(param1,1).setVisible(param1,false);
         }
         else if(Boolean(param2.isChangeable()) && !this._strategyParams.changeableAvailable)
         {
            this.setRes.setFrame(param1,1).setVisible(param1,false);
         }
         else if(param2.state == PetStarGodSlot.SS_EMPTY)
         {
            this.setRes.setFrame(param1,1).setVisible(param1,true);
         }
         else if(param2.state == PetStarGodSlot.SS_AVAILABLE)
         {
            this.setRes.setFrame(param1,2).setVisible(param1,true);
            if(this._strategyParams.banRed && param2.quality == PetStarGodSlot.SQ_RED)
            {
               this.setRes.setVisible(param1,false);
            }
         }
      }
      
      override protected function onClickConfirm() : void
      {
         if(null == _petBriefInfo)
         {
            return;
         }
         if(_params.confirmFunc != null && _params.confirmFunc.length == 1)
         {
            applyCallback(_params.confirmFunc,[_petBriefInfo]);
         }
         else
         {
            applyCallback(_params.confirmFunc);
         }
      }
      
      private function onClickChange(param1:*) : void
      {
         this.onChange(this.findSlotIndexByTarget(param1));
      }
      
      private function onClickChangeBrief(param1:*) : void
      {
         this.onChange(this.findSlotIndexByTarget(param1));
      }
      
      private function findSlotIndexByTarget(param1:*) : int
      {
         var _loc2_:* = param1;
         while((_loc2_.name as String).indexOf("spSlot_") != 0 && _loc2_.parent != null)
         {
            _loc2_ = _loc2_.parent;
         }
         return parseInt((_loc2_.name as String).split("_")[1]);
      }
      
      private function onChange(param1:int) : void
      {
         var slotIndex:int = param1;
         if(this._strategyParams.customizeFunction != null)
         {
            if(this._strategyParams.customizeFunction.length == 1)
            {
               applyCallback(this._strategyParams.customizeFunction,[slotIndex]);
            }
            else
            {
               if(this._strategyParams.customizeFunction.length != 2)
               {
                  throw new Error("Invalid params length of customizeFunction.");
               }
               applyCallback(this._strategyParams.customizeFunction,[slotIndex,_petBriefInfo]);
            }
            return;
         }
         if(this._strategyParams.changeableSkipChoose && Boolean(this.findStargod(slotIndex).isChangeable()))
         {
            this.onChoose(slotIndex,this.findStargod(slotIndex).defineIdSource);
            return;
         }
         if(this._strategyParams.standByStargods.length == 1)
         {
            this.onChoose(slotIndex,this._strategyParams.standByStargods[0].defineId);
            return;
         }
         new SelectStargodItemPanel(this._strategyParams.standByStargodIdListAfterFilter,function(param1:Array):*
         {
            onChoose(slotIndex,param1[0]);
         },1,this._strategyParams.chooseUrl,this._strategyParams.chooseCls).show();
      }
      
      private function onChoose(param1:int, param2:int) : void
      {
         if(!this._strategyParams.changeableSkipChoose || !this.findStargod(param1).isChangeable())
         {
            if(!this.validateReplace(param1,param2))
            {
               return;
            }
         }
         var _loc3_:PetStarGodSlot = PetStarGodSlot.valueOf(param2 + ":" + 1,param1);
         if(this._strategyParams.soloReplaceFunc != null)
         {
            if(this._strategyParams.soloReplaceFunc.length == 2)
            {
               applyCallback(this._strategyParams.soloReplaceFunc,[param1,_loc3_]);
            }
            else
            {
               applyCallback(this._strategyParams.soloReplaceFunc,[param1,_loc3_,_petBriefInfo]);
            }
            return;
         }
         this.spliceChangeById(param1);
         this._changeList.push({
            "id":param1,
            "slot":_loc3_
         });
         this.updateStargod();
         if(this._strategyParams.afterReplaceFunc != null)
         {
            applyCallback(this._strategyParams.afterReplaceFunc);
         }
      }
      
      private function spliceChangeById(param1:int) : void
      {
         var _loc2_:int = -1;
         var _loc3_:int = 0;
         while(_loc3_ < this._changeList.length)
         {
            if(param1 == this.getSlotId(this._changeList[_loc3_]))
            {
               this._changeList.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         if(_loc2_ == -1)
         {
            if(this._changeList.length >= this._strategyParams.changeCount)
            {
               this._changeList.shift();
            }
         }
      }
      
      private function onPackSequenceUpdate(param1:PetDataEvent) : void
      {
         this.updateStargod();
      }
      
      private function recStargodList() : Vector.<PetStarGodSlot>
      {
         var slotsSequence:String = this.recStargodListToId(this._strategyParams.recShownRed).map(function(param1:int, ... rest):String
         {
            return [param1,_strategyParams.standByStargodLevel].join(":");
         }).join("#");
         return PetStarGodSlot.valuesOf(slotsSequence);
      }
      
      private function recStargodListToId(param1:Boolean) : Array
      {
         var hypoPet:IdealHypotheticalPet = null;
         var isRed:Boolean = param1;
         try
         {
            hypoPet = this._idealSvc.getHypotheticalPet(this._petBriefInfo.raceId,isRed ? [IdealPetEraTemplate.STARGOD_REC_RED,IdealPetEraTemplate.STARGOD_CHANGEABLE_RED] : [IdealPetEraTemplate.STARGOD_REC_GOLD,IdealPetEraTemplate.STARGOD_CHANGEABLE_GOLD]);
            return hypoPet.stargod.getFullDefines();
         }
         catch(e:Error)
         {
            return isRed ? [66] : [51];
         }
      }
      
      private function checkFullGold() : Boolean
      {
         var _loc2_:PetStarGodSlot = null;
         if(null == _petBriefInfo || !this._strategyParams.needCheckFullGold)
         {
            return false;
         }
         var _loc1_:Vector.<PetStarGodSlot> = _petBriefInfo.starGod.slots;
         for each(_loc2_ in _loc1_)
         {
            if(!_loc2_.isAvailable())
            {
               return false;
            }
            if(_loc2_.quality != PetStarGodSlot.SQ_RED)
            {
               if(_loc2_.quality < PetStarGodSlot.SQ_GOLD || !_loc2_.isMaxLevel)
               {
                  return false;
               }
            }
         }
         if(this._strategyParams.isFullGoldFunction != null)
         {
            applyCallback(this._strategyParams.isFullGoldFunction,[_petBriefInfo]);
            return true;
         }
         NewDialog.showSucceedMessage("你的精灵已经满星神了！");
         return true;
      }
      
      private function checkNotAllSlots() : Boolean
      {
         var _loc1_:PetStarGodSlot = null;
         return false;
      }
      
      private function validateReplace(param1:int, param2:int) : Boolean
      {
         if(_petBriefInfo == null)
         {
            return true;
         }
         if(this.findPackageExist(param2))
         {
            NewDialog.showFailMessage("该精灵的星神专用背包中已有" + this._starItemSvc.getStarGodItemById(param2).name);
            return false;
         }
         if(Boolean(this.findStargod(param1).isAvailable()) && this.findStargod(param1).getStarGodItem().quality > this._starItemSvc.getStarGodItemById(param2).quality)
         {
            NewDialog.showFailMessage("原来的星神品质比较高哦！");
            return false;
         }
         if(this._stargodSvc.checkCanEquipStargodOnPet(param2,_petBriefInfo.raceId) != 1)
         {
            NewDialog.showFailMessage("安装这个星神不会增加战斗力哦！");
            return false;
         }
         var _loc3_:Array = this._changeList.concat();
         this.spliceChangeById(param1);
         var _loc4_:Boolean = true;
         var _loc5_:int = 0;
         while(_loc5_ < this.savedCopy.length)
         {
            if(!(!this.findStargod(_loc5_).isAvailable() || Boolean(this.findStargod(_loc5_).isChangeable())))
            {
               if(_loc5_ == param1)
               {
                  if(this.findStargod(_loc5_).defineId == param2)
                  {
                     NewDialog.showFailMessage("不需要安装这个星神哦！");
                     _loc4_ = false;
                  }
               }
               else if(this._stargodSvc.getPropertyByDefineId(this.findStargod(_loc5_).defineId) == this._stargodSvc.getPropertyByDefineId(param2))
               {
                  NewDialog.showFailMessage("你已经装备了相同属性的星神哦！");
                  _loc4_ = false;
               }
            }
            _loc5_++;
         }
         this._changeList = _loc3_.concat();
         return _loc4_;
      }
      
      public function allMaxGoldKeepRedList() : Vector.<PetStarGodSlot>
      {
         var _loc4_:int = 0;
         var _loc5_:PetStarGodSlot = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc1_:Vector.<PetStarGodSlot> = this.recStargodList();
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         _loc4_ = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc2_.push(-1);
            _loc3_.push(-1);
            _loc4_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _petBriefInfo.starGod.slots.length)
         {
            _loc5_ = _petBriefInfo.starGod.slots[_loc4_];
            if(!_loc5_.isChangeable())
            {
               if(Boolean(_loc5_.isAvailable()) && _loc5_.quality == PetStarGodSlot.SQ_RED)
               {
                  _loc2_[_loc4_] = _loc5_.defineId;
                  _loc3_[_loc4_] = this._strategyParams.standByStargodLevel;
                  _loc7_ = this.checkTypeInVectorIndex(_loc5_,_loc1_);
                  if(_loc7_ != -1)
                  {
                     _loc1_.splice(_loc7_,1);
                  }
               }
            }
            _loc4_++;
         }
         _loc4_ = 0;
         for(; _loc4_ < _petBriefInfo.starGod.slots.length; _loc4_++)
         {
            _loc5_ = _petBriefInfo.starGod.slots[_loc4_];
            if(!_loc5_.isChangeable())
            {
               if(_loc5_.isAvailable())
               {
                  if(_loc5_.quality == PetStarGodSlot.SQ_RED)
                  {
                     continue;
                  }
                  _loc12_ = this.checkInVectorIndex(_loc5_,_loc1_);
                  if(_loc12_ != -1)
                  {
                     _loc2_[_loc4_] = _loc5_.defineId;
                     _loc3_[_loc4_] = this._strategyParams.standByStargodLevel;
                     _loc1_.splice(_loc12_,1);
                     continue;
                  }
               }
               _loc8_ = 51;
               _loc9_ = this.checkHasSpecialIndex(_loc8_,_loc1_);
               _loc10_ = _loc9_ != -1 ? _loc9_ : 0;
               _loc11_ = this.findNextEmptySlot(_loc2_);
               _loc2_[_loc11_] = _loc1_[_loc10_].defineId;
               _loc3_[_loc11_] = this._strategyParams.standByStargodLevel;
               _loc1_.splice(_loc10_,1);
            }
         }
         var _loc6_:String = "";
         _loc4_ = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc6_ += _loc6_ == "" ? "" : "#";
            _loc6_ += _loc2_[_loc4_] + ":" + _loc3_[_loc4_];
            _loc4_++;
         }
         return PetStarGodSlot.valuesOf(_loc6_);
      }
      
      private function findNextEmptySlot(param1:Array) : int
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_] == -1)
            {
               return _loc2_;
            }
            _loc2_++;
         }
         return -1;
      }
      
      private function checkInVectorIndex(param1:PetStarGodSlot, param2:Vector.<PetStarGodSlot>) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1.defineId == param2[_loc3_].defineId)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      private function checkHasSpecialIndex(param1:int, param2:Vector.<PetStarGodSlot>) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1 == param2[_loc3_].defineId)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      private function checkTypeInVectorIndex(param1:PetStarGodSlot, param2:Vector.<PetStarGodSlot>) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(this._stargodSvc.getPropertyByDefineId(param1.defineId) == this._stargodSvc.getPropertyByDefineId(param2[_loc3_].defineId))
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      public function allMaxRedList() : Vector.<PetStarGodSlot>
      {
         var _loc1_:Array = this.recStargodListToId(true);
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc2_ += _loc2_ == "" ? "" : "#";
            _loc2_ += _loc1_[_loc3_] + ":" + this._strategyParams.standByStargodLevel;
            _loc3_++;
         }
         return PetStarGodSlot.valuesOf(_loc2_);
      }
      
      private function findPackageExist(param1:int) : Boolean
      {
         if(null == _petBriefInfo)
         {
            return false;
         }
         return _petBriefInfo.starGodUniquePack.indexOf(param1) != -1;
      }
   }
}

