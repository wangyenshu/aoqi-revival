// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.powermeter
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.powermeter.uppanel.UpGiftPanel;
   import mmo.aoqiguide.powermeter.uppanel.UpPotential;
   import mmo.aoqiguide.powermeter.uppanel.UpStarGodPanel;
   import mmo.aoqiguide.powermeter.uppanel.UpStudyPanel;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.McButtonHelper;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.chat.IChatService;
   import mmo.interfaces.chat.ShareTypes;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.dianfengperfect.IDianFengPerfectPetService;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.goldperfectpet.GoldPerfectInfo;
   import mmo.interfaces.goldperfectpet.IGoldPerfectPetService;
   import mmo.interfaces.guardsystem.IGuardSystemService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.guardstone.GuardStone;
   import mmo.interfaces.material.guardstone.IGuardStoneService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataType;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetStarGod;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.proficient.IProficientService;
   import mmo.interfaces.proficient.ProIconType;
   import mmo.interfaces.stargod.IStarGodService;
   import mmo.interfaces.vip.IVipService;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.util.component.tabhost.TabHost;
   import mmo.util.component.tabhost.TabHostEvent;
   
   public class PowerMeterMainPanel extends InteractDialogBase
   {
      
      public static const PT_NORMAL:int = 0;
      
      public static const PT_LEGENDARY:int = 1;
      
      public static const PT_BIG_PET:int = 2;
      
      public static const PT_GOD_JOB:int = 3;
      
      public static const PT_GOD_JOB_BIG_PET:int = 4;
      
      private var _index:int;
      
      private var _selectPetId:int = 0;
      
      private var _bagPetInfo:Array;
      
      private var _pPetInfo:PetBriefInfo;
      
      private var _petIconContainer:Sprite;
      
      private var _btnPet:Vector.<MovieClip>;
      
      private var _spInfo:MovieClip;
      
      private var _btnLevel:MovieClip;
      
      private var _btnEquip:MovieClip;
      
      private var _btnGift:MovieClip;
      
      private var _btnStudy:MovieClip;
      
      private var _btnStarGod:MovieClip;
      
      private var _btnGuardStone:MovieClip;
      
      private var _btnPotential:MovieClip;
      
      private var _petType:int = 0;
      
      private var _perfectId:int;
      
      private var _goldPerfctData:GoldPerfectInfo;
      
      private var _btnHandler:MovieClip;
      
      private var _curTab:int = 0;
      
      private var _packageTab:TabHost;
      
      private var _petIconSvc:IPetIcon = ServiceContainer.getService(IPetIcon) as IPetIcon;
      
      private var _starGodSvc:IStarGodService = ServiceContainer.getService(IStarGodService) as IStarGodService;
      
      private var _petDataSvc:IPetDataService = ServiceContainer.getService(IPetDataService) as IPetDataService;
      
      private var _petDicService:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
      
      private var _equipmentService:IEquipment4PetService;
      
      private var _goldPerfectSvc:IGoldPerfectPetService;
      
      public function PowerMeterMainPanel(param1:int = 0)
      {
         super(PowerConst.ResUrlMain,"mmo.aoqiguide.MainPanel_Res",false);
         this._selectPetId = param1;
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         var index:int = 0;
         var res:MovieClip = param1;
         var handleSync:Function = function():void
         {
            ++index;
            if(index == 2)
            {
               initPanel();
            }
         };
         super.initComponent(res);
         this._spInfo = _res["spInfo"] as MovieClip;
         this._petIconContainer = _res["peticon"] as Sprite;
         index = 0;
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IGoldPerfectPetService,function(param1:IGoldPerfectPetService, param2:Object):void
         {
            _goldPerfectSvc = param1;
            handleSync();
         });
         ServiceContainer.tryGetService(IEquipment4PetService,function(param1:IEquipment4PetService, param2:Object):void
         {
            _equipmentService = param1;
            handleSync();
         });
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnLevel",this.onUpLevel);
         _clickHelper.regClickFunc("btnGift",this.onUpGift);
         _clickHelper.regClickFunc("btnStudy",this.onUpStudy);
         _clickHelper.regClickFunc("btnStarGod",this.onUpGod);
         _clickHelper.regClickFunc("btnGuardStone",this.onUpGuard);
         _clickHelper.regClickFunc("btnPotential",this.onUpPotential);
         _clickHelper.regClickFunc("btnRecommad",this.onRecommadPet);
         _clickHelper.regClickFunc("btnMainPanel",this.onMainPanel);
         _clickHelper.regRegexFunc("btnPet[0-9]+",this.onChoosePet);
         _clickHelper.regClickFunc("btnPerfect",this.showPerfectPanel);
         _clickHelper.regClickFunc("btnShowPerfect",this.onShowPerfect);
         _clickHelper.regClickFunc("btnEquip",this.onUpEquip);
      }
      
      private function initPanel() : void
      {
         this._btnPet = new Vector.<MovieClip>();
         var _loc1_:int = 0;
         while(_loc1_ < 12)
         {
            this._btnPet[_loc1_] = _res["btnPet" + _loc1_] as MovieClip;
            this._btnPet[_loc1_].gotoAndStop(1);
            this._btnPet[_loc1_].buttonMode = true;
            this._btnPet[_loc1_].mouseChildren = false;
            _loc1_++;
         }
         this._btnHandler = _res["btnHandler"] as MovieClip;
         this._btnHandler.gotoAndStop(3);
         this._packageTab = new TabHost(_res,2);
         this._packageTab.setSelected(0);
         this._packageTab.addEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChange);
         var _loc2_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.ZdlTip",curDomain) as Sprite;
         TipsManager.getInstance().addCustomTips(_res["mcZdlDesc"],_loc2_);
         this._index = 0;
         if(this._selectPetId != 0)
         {
            this._index = -1;
            this._btnPet[0].gotoAndStop(1);
            this.showPetInfo(this._petDataSvc.getPetByPetId(this._selectPetId));
         }
         this.onTabChange(0);
      }
      
      private function setButton() : void
      {
         this._spInfo.gotoAndStop(this._petType + 1);
         this._btnLevel = this._spInfo["btnLevel"] as MovieClip;
         this._btnGift = this._spInfo["btnGift"] as MovieClip;
         if(this._petType == PT_GOD_JOB || this._petType == PT_GOD_JOB_BIG_PET)
         {
            this._btnEquip = this._spInfo["btnEquip"] as MovieClip;
            TextField(this._spInfo["equipinfo"]).mouseEnabled = false;
            this._btnEquip.buttonMode = true;
            McButtonHelper.setupMcButton(this._btnEquip);
         }
         else
         {
            this._btnStudy = this._spInfo["btnStudy"] as MovieClip;
            this._btnStudy.buttonMode = true;
            McButtonHelper.setupMcButton(this._btnStudy);
            TextField(this._spInfo["studyinfo"]).mouseEnabled = false;
         }
         this._btnStarGod = this._spInfo["btnStarGod"] as MovieClip;
         this._btnPotential = this._spInfo["btnPotential"] as MovieClip;
         McButtonHelper.setupMcButton(this._btnLevel);
         McButtonHelper.setupMcButton(this._btnGift);
         McButtonHelper.setupMcButton(this._btnStarGod);
         McButtonHelper.setupMcButton(this._btnPotential);
         this._btnLevel.buttonMode = true;
         this._btnGift.buttonMode = true;
         this._btnStarGod.buttonMode = true;
         this._btnPotential.buttonMode = true;
         TextField(this._spInfo["godinfo"]).mouseEnabled = false;
         TextField(this._spInfo["levelinfo"]).mouseEnabled = false;
         TextField(this._spInfo["giftinfo"]).mouseEnabled = false;
         TextField(this._spInfo["potentialinfo"]).mouseEnabled = false;
         if(this._petType == PT_NORMAL)
         {
            this._btnGuardStone = this._spInfo["btnGuardStone"] as MovieClip;
            McButtonHelper.setupMcButton(this._btnGuardStone);
            this._btnGuardStone.buttonMode = true;
            TextField(this._spInfo["guardinfo"]).mouseEnabled = false;
         }
      }
      
      private function onTabChange(param1:*) : void
      {
         var _loc4_:PetIconContainer = null;
         var _loc2_:Array = [PetDataType.PK_PET,PetDataType.BANE_PET];
         if(param1 is TabHostEvent)
         {
            this._bagPetInfo = this._petDataSvc.getMyPets(_loc2_[this._packageTab.getSelected()]);
         }
         else
         {
            this._bagPetInfo = this._petDataSvc.getMyPets(_loc2_[int(param1)]);
         }
         var _loc3_:int = 0;
         while(_loc3_ < 12)
         {
            DisplayUtil.clearContainer(this._btnPet[_loc3_]["icon"]);
            if(_loc3_ < this._bagPetInfo.length)
            {
               _loc4_ = this._petIconSvc.getPetIcon(this._bagPetInfo[_loc3_].faceId,PetIconType.FANG);
               _loc4_.x = 35;
               _loc4_.y = 35;
               _loc4_.mouseEnabled = false;
               _loc4_.mouseChildren = false;
               Sprite(this._btnPet[_loc3_]["icon"]).addChild(_loc4_);
            }
            _loc3_++;
         }
         if(this._bagPetInfo.length > 0 && this._index >= 0)
         {
            this._index = 0;
            this._btnPet[0].gotoAndStop(2);
            this.showPetInfo(this._bagPetInfo[0]);
         }
      }
      
      private function showPetInfo(param1:PetBriefInfo = null) : void
      {
         var _loc2_:PetDictionaryDataItem = this._petDicService.getDataItemByRaceId(param1.raceId);
         if(Boolean(_loc2_.isGodJob()) && Boolean(_loc2_.isLargePet()))
         {
            this._petType = PT_GOD_JOB_BIG_PET;
         }
         else if(_loc2_.isGodJob())
         {
            this._petType = PT_GOD_JOB;
         }
         else if(_loc2_.isLargePet())
         {
            this._petType = PT_BIG_PET;
         }
         else if(_loc2_.isSuperGodPet())
         {
            this._petType = PT_LEGENDARY;
         }
         else
         {
            this._petType = PT_NORMAL;
         }
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         if(param1 == null)
         {
            this._res["spPetSign"].visible = false;
         }
         else
         {
            _loc3_.handlePetSign(param1.raceId,_res["spPetSign"]);
         }
         this.setButton();
         if(_loc2_.isGodJob())
         {
            this.setEquipInfo(param1);
         }
         else
         {
            this.setStudyInfo(param1);
         }
         this.setGiftInfo(param1);
         this.setLevelInfo(param1);
         this.setStarGodInfo(param1);
         this.setPetPowerInfo(param1);
         this.setPotentialInfo(param1);
         this.checkPetCanPerfect(param1.raceId);
         if(this._petType == PT_NORMAL)
         {
            this.setGuardStoneInfo(param1);
         }
         this._pPetInfo = param1;
         if(param1.battlePower >= this.getPetExtremenPower(param1))
         {
            this._btnHandler.gotoAndStop(2);
         }
      }
      
      private function getPetExtremenPower(param1:PetBriefInfo) : int
      {
         if(param1 == null)
         {
            return 0;
         }
         var _loc2_:* = 0;
         var _loc3_:PetDictionaryDataItem = this._petDicService.getDataItemByRaceId(param1.raceId);
         _loc2_ = param1.petExtremePower;
         if(!_loc3_.isGodJob() && DateUtil.getServerTimeInMS() < new Date(2017,0,7).time)
         {
            _loc2_ -= 3600;
         }
         return _loc2_;
      }
      
      private function onShowPerfect() : void
      {
         var _loc1_:IChatService = ServiceContainer.getService(IChatService);
         _loc1_.showSharePanel(ShareTypes.PetInfo,{"petInfo":this._pPetInfo});
      }
      
      private function onMainPanel() : void
      {
         this.close();
         AoqiGuideManager.instance.showMainPanel();
      }
      
      private function checkPetCanPerfect(param1:int) : void
      {
         this._goldPerfctData = this._goldPerfectSvc.getInfoByConfigId(param1);
         if(this._goldPerfctData != null)
         {
            this._perfectId = param1;
            this._btnHandler.gotoAndStop(1);
         }
         else
         {
            this._btnHandler.gotoAndStop(3);
         }
      }
      
      private function showPerfectPanel() : void
      {
         var date:Date;
         var year:Number;
         var month:Number;
         var day:Number;
         var vipService:IVipService;
         this.close();
         date = DateUtil.getServerTime();
         year = date.fullYear;
         month = date.month + 1;
         day = date.date;
         if(this._petDataSvc.isPetRentSys(this._pPetInfo.id))
         {
            NewDialog.showMessage("该精灵为租借精灵，不能进行金钻极品。");
            return;
         }
         vipService = ServiceContainer.getService(IVipService);
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IDianFengPerfectPetService,function(param1:IDianFengPerfectPetService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Array = [2199,2200];
            if(Boolean(param1.isDianFengOnline()) && param1.getInfoByConfigId(_perfectId) != null)
            {
               param1.showDianFengPerfectPetPanelByConfig(_perfectId);
            }
            else if(_loc3_.indexOf(_perfectId) != -1 && Boolean(DateUtil.isAfterToday(2016,11,19)))
            {
               param1.showDianFengPerfectPetPanelByConfig(_perfectId,false);
            }
            else
            {
               showGoldPerfect();
            }
         });
      }
      
      private function showGoldPerfect() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IGoldPerfectPetService,function(param1:IGoldPerfectPetService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showGoldPerfectPetPanelByConfig(_perfectId);
         });
      }
      
      private function setLevelInfo(param1:PetBriefInfo) : void
      {
         var _loc2_:int = 0;
         McDigitHelper.intToMCAuto(param1.level,this._spInfo["levelCount"]);
         this._spInfo["levelinfo"].text = param1.curLevelPower + "/" + param1.maxLevelPower;
         _loc2_ = int(param1.curLevelPower * 100 / param1.maxLevelPower);
         MovieClip(this._btnLevel.getChildByName("levelplan")).gotoAndStop(_loc2_);
         _loc2_ = int(param1.curLevelPower / param1.maxLevelPower * 10);
         MovieClip(this._spInfo["leveltxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc2_]);
         TipsManager.getInstance().removeTips(this._btnLevel);
         var _loc3_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.LevelTip",curDomain) as Sprite;
         _loc3_["curLevel"].text = param1.curLevelPower.toString();
         _loc3_["maxLevel"].text = param1.maxLevelPower.toString();
         TipsManager.getInstance().addCustomTips(this._btnLevel,_loc3_,null,0,0,0);
      }
      
      private function setGiftInfo(param1:PetBriefInfo) : void
      {
         var _loc2_:int = int(param1.curGiftPower);
         var _loc3_:int = int(param1.maxGiftPower);
         _loc2_ = Math.min(_loc3_,_loc2_);
         this._spInfo["giftinfo"].text = _loc2_.toString();
         this._spInfo["maxgiftinfo"].text = "/" + _loc3_.toString();
         MovieClip(this._spInfo["gift"]).gotoAndStop(7 - param1.gift);
         var _loc4_:int = int(_loc2_ * 100 / _loc3_);
         if(_loc4_ <= 0)
         {
            _loc4_ = 1;
         }
         MovieClip(this._btnGift.getChildByName("giftplan")).gotoAndStop(_loc4_);
         var _loc5_:int = Math.min(int(_loc2_ / _loc3_ * 10),PowerConst.PET_VALUE.length - 1);
         MovieClip(this._spInfo["gifttxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc5_]);
         TipsManager.getInstance().removeTips(this._btnGift);
         var _loc6_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.GiftTip",curDomain) as Sprite;
         _loc6_["gift"].text = _loc2_.toString();
         _loc6_["maxgift"].text = _loc3_.toString();
         TipsManager.getInstance().addCustomTips(this._btnGift,_loc6_);
      }
      
      private function setEquipInfo(param1:PetBriefInfo) : void
      {
         var _loc8_:MovieClip = null;
         var _loc2_:int = int(param1.equipmentPower);
         var _loc3_:int = int(param1.equipmentMaxPower);
         this._spInfo["equipinfo"].text = _loc2_.toString();
         this._spInfo["maxequipinfo"].text = "/" + _loc3_.toString();
         var _loc4_:int = int(_loc2_ * 100 / _loc3_);
         if(_loc4_ <= 0)
         {
            _loc4_ = 1;
         }
         MovieClip(this._btnEquip.getChildByName("equipplan")).gotoAndStop(_loc4_);
         _loc4_ = int(_loc2_ / _loc3_ * 10);
         MovieClip(this._spInfo["equiptxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc4_]);
         var _loc5_:Vector.<Sprite> = this._equipmentService.getIconByString(param1.equipmentSlotSequence,true,0,0,0,this._pPetInfo);
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc8_ = this._spInfo["equip" + _loc6_];
            DisplayUtil.clearContainer(_loc8_);
            if(_loc5_[_loc6_] != null)
            {
               MovieClip(_loc8_).addChild(_loc5_[_loc6_]);
            }
            _loc6_++;
         }
         TipsManager.getInstance().removeTips(this._btnEquip);
         var _loc7_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.EquipTip",curDomain) as Sprite;
         _loc7_["curEquip"].text = _loc2_.toString();
         _loc7_["maxEquip"].text = _loc3_.toString();
         TipsManager.getInstance().addCustomTips(this._btnEquip,_loc7_);
      }
      
      private function setStudyInfo(param1:PetBriefInfo) : void
      {
         var _loc2_:int = int(param1.curAppPower);
         var _loc3_:int = int(param1.maxAppPower);
         this._spInfo["studyinfo"].text = _loc2_.toString();
         this._spInfo["maxstudyinfo"].text = "/" + _loc3_.toString();
         var _loc4_:int = int(_loc2_ * 100 / _loc3_);
         if(_loc4_ <= 0)
         {
            _loc4_ = 1;
         }
         MovieClip(this._btnStudy.getChildByName("studyplan")).gotoAndStop(_loc4_);
         _loc4_ = int(_loc2_ / _loc3_ * 10);
         MovieClip(this._spInfo["studytxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc4_]);
         var _loc5_:int = 0;
         while(_loc5_ < 3)
         {
            MovieClip(this._spInfo["sy" + _loc5_]).gotoAndStop(_loc2_ % 10 + 1);
            _loc2_ = int(_loc2_ / 10);
            _loc5_++;
         }
         TipsManager.getInstance().removeTips(this._btnStudy);
         var _loc6_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.StudyTip",curDomain) as Sprite;
         _loc6_["study"].text = _loc2_.toString();
         _loc6_["maxstudy"].text = _loc3_.toString();
         TipsManager.getInstance().addCustomTips(this._btnStudy,_loc6_);
      }
      
      private function setStarGodInfo(param1:PetBriefInfo) : void
      {
         var _loc10_:Sprite = null;
         var _loc11_:Sprite = null;
         var _loc2_:int = int(param1.curStarGodPower);
         var _loc3_:int = int(param1.maxStarGodPower);
         TipsManager.getInstance().removeTips(this._btnStarGod);
         var _loc4_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.GodTip",curDomain) as Sprite;
         _loc4_["stargod"].text = _loc2_.toString();
         _loc4_["maxstargod"].text = _loc3_.toString();
         TipsManager.getInstance().addCustomTips(this._btnStarGod,_loc4_);
         this._spInfo["godinfo"].text = _loc2_.toString();
         this._spInfo["maxgodinfo"].text = "/" + _loc3_.toString();
         var _loc5_:int = int(param1.curStarGodPower * 100 / _loc3_);
         if(_loc5_ <= 0)
         {
            _loc5_ = 1;
         }
         MovieClip(this._btnStarGod.getChildByName("godplan")).gotoAndStop(_loc5_);
         _loc5_ = int(param1.curStarGodPower / _loc3_ * 10);
         MovieClip(this._spInfo["godtxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc5_]);
         var _loc6_:PetStarGod = param1.starGod;
         var _loc7_:Array = [32,26];
         var _loc8_:int = int(param1.dictData.maxStarGod);
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_)
         {
            if(_loc9_ >= _loc6_.slots.length)
            {
               break;
            }
            _loc10_ = this._spInfo["god" + _loc9_] as Sprite;
            DisplayUtil.clearContainer(_loc10_);
            if(_loc6_.slots[_loc9_].isAvalible())
            {
               _loc11_ = this._starGodSvc.getStarGod(_loc6_.slots[_loc9_].toString(),_loc9_);
               _loc10_.addChild(_loc11_);
            }
            _loc9_++;
         }
      }
      
      private function setGuardStoneInfo(param1:PetBriefInfo) : void
      {
         var guardTip:Sprite;
         var addPropertyValue:int;
         var frame:int;
         var mcGuardStone:MovieClip = null;
         var guardStoneService:IGuardStoneService = null;
         var guardStone:GuardStone = null;
         var petInfo:PetBriefInfo = param1;
         TipsManager.getInstance().removeTips(this._btnGuardStone);
         guardTip = InstanceUtil.getInstance("mmo.aoqiguide.GuardTip",curDomain) as Sprite;
         mcGuardStone = this._spInfo["mcGuardStone"] as MovieClip;
         TipsManager.getInstance().removeTips(mcGuardStone);
         addPropertyValue = 0;
         if(petInfo.guardStoneId == 0)
         {
            mcGuardStone.gotoAndStop(1);
            mcGuardStone.visible = false;
         }
         else
         {
            guardStoneService = ServiceContainer.getService(IGuardStoneService);
            guardStone = guardStoneService.getGuardStoneById(petInfo.guardStoneId);
            addPropertyValue = int(petInfo.curGuardStonePower);
            mcGuardStone.visible = true;
            mcGuardStone.gotoAndStop(guardStone.qualityLevel);
            TextField(mcGuardStone["txtName"]).text = guardStone.name;
            ServiceContainer.tryGetService(IGuardSystemService,function(param1:IGuardSystemService, param2:Object):void
            {
               param1.addGuardStoneTips(mcGuardStone,petInfo.guardStoneId);
            });
         }
         guardTip["guard"].text = String(petInfo.curGuardStonePower);
         TipsManager.getInstance().addCustomTips(this._btnGuardStone,guardTip);
         this._spInfo["guardinfo"].text = String(petInfo.curGuardStonePower);
         frame = int(petInfo.curGuardStonePower * 100 / PowerConst.GUARDSTONE);
         if(frame <= 0)
         {
            frame = 1;
         }
         MovieClip(this._btnGuardStone.getChildByName("guardplan")).gotoAndStop(frame);
         if(addPropertyValue < 0)
         {
            addPropertyValue = 0;
         }
         frame = int(addPropertyValue / PowerConst.GUARDSTONE * 10);
         MovieClip(this._spInfo["guardtxt"]).gotoAndStop(PowerConst.PET_VALUE[frame]);
      }
      
      private function setPetPowerInfo(param1:PetBriefInfo) : void
      {
         var _loc2_:int = int(param1.battlePower / this.getPetExtremenPower(param1) * 10);
         MovieClip(_res["powertxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc2_]);
         var _loc3_:PetDictionaryDataItem = this._petDicService.getDataItemByRaceId(param1.raceId);
         _res["petname"].text = param1.name;
         DisplayUtil.clearContainer(this._petIconContainer);
         var _loc4_:PetIconContainer = this._petIconSvc.getPetIcon(param1.faceId);
         this._petIconContainer.addChild(_loc4_);
         var _loc5_:Sprite = _res["mcZdlDesc"];
         McDigitHelper.intToMCAuto(param1.battlePower,_loc5_["curPower"]);
         McDigitHelper.intToMCAuto(this.getPetExtremenPower(param1),_loc5_["maxPower"]);
         var _loc6_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc6_.addPetDetails(_res,param1.raceId);
      }
      
      private function setPotentialInfo(param1:PetBriefInfo) : void
      {
         var _loc6_:IProficientService = null;
         var _loc2_:int = int(param1.proficientPower / PowerConst.POTENTIAL * 10);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         MovieClip(this._spInfo["potentialtxt"]).gotoAndStop(PowerConst.PET_VALUE[_loc2_]);
         var _loc3_:int = param1.proficientLevel < 0 ? 0 : int(param1.proficientLevel);
         McDigitHelper.intToMCAuto(_loc3_,this._spInfo["potentialCount"]);
         this._spInfo["potentialinfo"].text = String(param1.proficientPower);
         _loc2_ = int(param1.proficientPower / PowerConst.POTENTIAL * 100);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         MovieClip(this._btnPotential["potentialplan"]).gotoAndStop(_loc2_);
         var _loc4_:Sprite = this._spInfo["picon"] as Sprite;
         DisplayUtil.clearContainer(_loc4_);
         if(param1.proficientId > 0)
         {
            _loc6_ = ServiceContainer.getService(IProficientService);
            _loc4_.addChild(_loc6_.getProficientIcon(param1.proficientId,param1.proficientLevel,ProIconType.LOG_TYPE));
         }
         TipsManager.getInstance().removeTips(this._btnPotential);
         var _loc5_:Sprite = InstanceUtil.getInstance("mmo.aoqiguide.PotentialTip",curDomain) as Sprite;
         _loc5_["curPower"].text = String(param1.proficientPower);
         _loc5_["maxPower"].text = String(PowerConst.POTENTIAL);
         TipsManager.getInstance().addCustomTips(this._btnPotential,_loc5_);
      }
      
      private function onUpEquip() : void
      {
      }
      
      private function onUpLevel() : void
      {
         ActUtil.toShowNewAct("strengthguide2023","showMainPanel_1");
      }
      
      private function onUpGift() : void
      {
         new UpGiftPanel().show();
      }
      
      private function onUpStudy() : void
      {
         new UpStudyPanel().show();
      }
      
      private function onUpGod() : void
      {
         new UpStarGodPanel().show();
      }
      
      private function onUpPotential() : void
      {
         new UpPotential().show();
      }
      
      private function onUpGuard() : void
      {
         var _loc1_:ICommonHud = ServiceContainer.getService(ICommonHud);
         _loc1_.showHudPanel("bqshouhushi");
      }
      
      private function onChoosePet(param1:String) : void
      {
         var _loc2_:int = int(param1.substring(6));
         if(_loc2_ == this._index)
         {
            return;
         }
         if(_loc2_ >= this._bagPetInfo.length)
         {
            return;
         }
         if(this._index >= 0)
         {
            this._btnPet[this._index].gotoAndStop(1);
         }
         this._btnPet[_loc2_].gotoAndStop(2);
         this._index = _loc2_;
         this.showPetInfo(this._bagPetInfo[_loc2_]);
      }
      
      private function onRecommadPet() : void
      {
         var _loc1_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc1_.loadAndInitNormalActivity("recommendpet","showMainPanel");
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         if(this._packageTab != null)
         {
            this._packageTab.removeEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChange);
            this._packageTab = null;
         }
      }
   }
}

