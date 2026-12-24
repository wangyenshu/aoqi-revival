// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   import com.adobe.utils.StringUtil;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import mmo.aoqiguide.ui.PanelBase;
   import mmo.common.AlignType;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationGridType;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.godattributes.GodAttributesData;
   import mmo.interfaces.pet.godattributes.IGodAttributes;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconEvent;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.play.dialog.InteractUtil;
   
   public class RecommandStrongestPetPanel extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.RecommandStrongPanel_res";
      
      private var _mcTab:Vector.<MovieClip> = new Vector.<MovieClip>();
      
      private var _selectTabId:int;
      
      private var _mcRecommadPet:MovieClip;
      
      private var mcJob:MovieClip;
      
      private var txtDesc:TextField;
      
      private var selectedId:int;
      
      private var mcPetIcon:MovieClip;
      
      private const Jod_Frame:Array = [1,22,19,16,13,10,4,25,7];
      
      private const JOB:Array = ["","利爪","魔法","射击","治疗","平衡","肉盾","英雄","召唤师","巨人"];
      
      private var _mcFormation:MovieClip;
      
      private var _txtDesc:TextField;
      
      private var _mcFormationName:MovieClip;
      
      private var _btnGetPet:Vector.<SimpleButton> = new Vector.<SimpleButton>();
      
      private var _petRaceId:Array = [];
      
      private const MOV_FRAME:Array = [1,7,13,19,23,3,11,19,15,7];
      
      private const FORMATION:int = 10;
      
      private const MAX_HEIGHT:int = 120;
      
      private const MAX_WIDTH:int = 50;
      
      private var _taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper);
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _petDicDataService:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
      
      private var _defaultTabId:int;
      
      private var _recommandConfigCls:Class = getDefinitionByName("mmo.aoqiguide.recommandconfig.RecommandConfig") as Class;
      
      private var _recommandFormation:Array = this._recommandConfigCls["RECOMMAND_FORMATION"];
      
      private var _recommandStrongestPet:Array = [];
      
      public function RecommandStrongestPetPanel(param1:int = 0)
      {
         var _loc3_:Array = null;
         this._defaultTabId = param1;
         var _loc2_:int = 0;
         while(_loc2_ < this._recommandConfigCls["RECOMMAND_STRONGEST_PET"].length)
         {
            _loc3_ = this._recommandConfigCls["RECOMMAND_STRONGEST_PET"][_loc2_];
            this._recommandStrongestPet.push(new RecommandPetInfo(_loc3_[0],_loc3_[1],_loc3_[2]));
            _loc2_++;
         }
         super(this.CLS_NAME);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         var _loc1_:int = 0;
         while(_loc1_ < 3)
         {
            this._mcTab[_loc1_] = panel["mcTab_" + _loc1_] as MovieClip;
            this._mcTab[_loc1_].gotoAndStop(1);
            _loc1_++;
         }
         this._mcTab[0].gotoAndStop(2);
         this._mcRecommadPet = panel["mcRecommadPet"] as MovieClip;
         this._mcRecommadPet.gotoAndStop(1);
         this.initRecommadPet();
         this.initClickHandler();
      }
      
      override protected function addToStage() : void
      {
         RecommandHelper.instance.cmdGetInfo(this.showPanel);
      }
      
      private function showPanel() : void
      {
         var _loc1_:String = "btnRecommad_" + this._defaultTabId;
         this.onRecommad(_loc1_);
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(panel,AlignType.NONE,PanelEffect.NONE,true,0,0);
      }
      
      private function initClickHandler() : void
      {
         regRegexListener("btnRecommad_[0-9]",this.onRecommad);
         regRegexListener("btnGet_[0-9]",this.onClickHowToGet);
         regRegexListener("job_[1-9]",this.onClickJob);
         regRegexListener("formation_[0-9]",this.onClickFormation);
         regRegexListener("btnDetail_[0-9]",this.onDetail);
      }
      
      private function onRecommad(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         this._mcTab[this._selectTabId].gotoAndStop(1);
         this._selectTabId = _loc2_;
         this._mcTab[this._selectTabId].gotoAndStop(2);
         this._mcRecommadPet.gotoAndStop(this._selectTabId + 1);
         var _loc3_:Array = [this.initRecommadPet,this.initFormation,this.initBossRival];
         InteractUtil.applyCallback(_loc3_[_loc2_]);
      }
      
      private function initRecommadPet() : void
      {
         var _loc2_:MovieClip = null;
         this.mcJob = this._mcRecommadPet["mcJob"];
         this.txtDesc = this._mcRecommadPet["txtDesc"];
         this.mcPetIcon = this._mcRecommadPet["mcPetIcon"] as MovieClip;
         this.mcPetIcon.gotoAndStop(1);
         this.selectedId = 1;
         var _loc1_:int = 1;
         while(_loc1_ <= this.Jod_Frame.length)
         {
            _loc2_ = this.mcJob["job_" + _loc1_];
            _loc2_.mouseChildren = false;
            _loc2_.buttonMode = true;
            TipsManager.getInstance().removeTips(_loc2_);
            TipsManager.getInstance().addTips(_loc2_,this.JOB[_loc1_]);
            _loc2_.gotoAndStop(1);
            _loc1_++;
         }
         this.mcJob.gotoAndStop(this.Jod_Frame[this.selectedId - 1]);
         MovieClip(this.mcJob["job_" + this.selectedId]).gotoAndStop(2);
         this.refreshJob();
         this.loadAllPetIcon();
      }
      
      private function initFormation() : void
      {
         this._mcFormationName = this._mcRecommadPet["mcForName"] as MovieClip;
         this.selectedId = 0;
         var _loc1_:int = 0;
         while(_loc1_ < 9)
         {
            this._btnGetPet[_loc1_] = this._mcRecommadPet["btnGet_" + _loc1_] as SimpleButton;
            _loc1_++;
         }
         this.refreshFormation();
      }
      
      private function initBossRival() : void
      {
         this._mcFormationName = this._mcRecommadPet["mcForName"] as MovieClip;
         this.selectedId = 1;
         var _loc1_:int = 0;
         while(_loc1_ < 9)
         {
            this._btnGetPet[_loc1_] = this._mcRecommadPet["btnGet_" + _loc1_] as SimpleButton;
            _loc1_++;
         }
         this.refreshFormation();
      }
      
      private function onClickFormation(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         if(_loc2_ == this.selectedId)
         {
            return;
         }
         MovieClip(this._mcFormation["formation_" + this.selectedId]).gotoAndStop(1);
         this.selectedId = _loc2_;
         this.refreshFormation();
      }
      
      private function playMovie() : void
      {
         if(this.MOV_FRAME[this.selectedId] == this._mcFormation.currentFrame)
         {
            return;
         }
         this._taskHelper.lockScreen(true);
         this._mcFormation.addFrameScript(this.MOV_FRAME[this.selectedId] - 1,function():*
         {
            var _loc2_:MovieClip = null;
            _mcFormation.stop();
            _mcFormation.addFrameScript(MOV_FRAME[selectedId] - 1,null);
            _taskHelper.lockScreen(false);
            var _loc1_:int = 0;
            while(_loc1_ < FORMATION)
            {
               _loc2_ = _mcFormation["formation_" + _loc1_];
               if(_loc2_ != null)
               {
                  if(_loc1_ == selectedId)
                  {
                     MovieClip(_mcFormation["formation_" + _loc1_]).gotoAndStop(2);
                  }
                  else
                  {
                     MovieClip(_mcFormation["formation_" + _loc1_]).gotoAndStop(1);
                  }
                  _loc2_.buttonMode = true;
                  _loc2_.mouseChildren = false;
               }
               _loc1_++;
            }
         });
         this._mcFormation.play();
      }
      
      private function refreshFormation() : void
      {
         var skill:int;
         var info:RecommandFormation = null;
         var petList:Array = null;
         var pet:Object = null;
         var formationModel:Formation = null;
         info = RecommandHelper.instance.formationArr[this.selectedId];
         this.getFormationPetRaceId(info);
         this._mcFormationName.gotoAndStop(info.forId);
         DisplayUtil.clearContainer(this._mcRecommadPet["formation"]);
         skill = int(this._interactHelper.getDefaultHeroSkillId(info.forPs,info.petArr));
         DisplayUtil.clearContainer(this._mcRecommadPet["heroSkill"]);
         this._interactHelper.addHeroSkillById(this._mcRecommadPet["heroSkill"],skill);
         petList = [];
         for each(pet in info.petArr)
         {
            petList.push(FormationPetInfo.parseInfo(pet));
         }
         formationModel = new Formation(info.forId,info.forLevel,info.forPs,0,skill);
         ServiceContainer.tryGetService(IFormationService,function(param1:IFormationService, param2:Object):*
         {
            var _loc3_:Sprite = _mcRecommadPet["formation"];
            param1.getOtherFormationImage(_loc3_,info.forId,info.forLevel,info.forPs,info.petArr);
            McDigitHelper.intToMCAuto(param1.getFormationBattlePower(formationModel,petList),_mcRecommadPet);
         });
      }
      
      private function getFormationPetRaceId(param1:RecommandFormation) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:PetDictionaryDataItem = null;
         var _loc7_:int = 0;
         var _loc5_:Array = param1.forPs.split("#");
         var _loc6_:int = 0;
         while(_loc6_ < _loc5_.length)
         {
            _loc2_ = parseInt(_loc5_[_loc6_]);
            if(_loc2_ > 0)
            {
               _loc3_ = this.getPetById(_loc2_,param1.petArr);
               _loc4_ = this._petDicDataService.getDataItemByRaceId(_loc3_);
               if(Boolean(_loc4_.isLargePet()) && FormationGridType.getStandPosition(_loc4_.gridType,_loc6_) != _loc6_)
               {
                  this._btnGetPet[_loc6_].visible = false;
               }
               else
               {
                  this._btnGetPet[_loc6_].visible = true;
                  this._petRaceId[_loc6_] = _loc3_;
               }
            }
            else if(_loc2_ < -10)
            {
               _loc2_ = int(Formation.petSeriesId2PetId(_loc2_));
               _loc3_ = this.getPetById(_loc2_,param1.petArr);
               _loc4_ = this._petDicDataService.getDataItemByRaceId(_loc3_);
               _loc7_ = this.getPositinByPetId(_loc2_,param1);
               if(_loc6_ == FormationGridType.getStandPosition(_loc4_.gridType,_loc7_))
               {
                  this._btnGetPet[_loc6_].visible = true;
                  this._petRaceId[_loc6_] = _loc3_;
               }
               else
               {
                  this._btnGetPet[_loc6_].visible = false;
               }
            }
            else
            {
               this._btnGetPet[_loc6_].visible = false;
            }
            _loc6_++;
         }
      }
      
      private function getPositinByPetId(param1:int, param2:RecommandFormation) : int
      {
         var _loc3_:int = -1;
         var _loc4_:Array = param2.forPs.split("#");
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(int(_loc4_[_loc5_]) == param1)
            {
               _loc3_ = _loc5_;
               break;
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      private function getPetById(param1:int, param2:Array) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1 == param2[_loc3_].id)
            {
               return param2[_loc3_].r;
            }
            _loc3_++;
         }
         return 0;
      }
      
      private function refreshJob() : void
      {
         if(this.Jod_Frame[this.selectedId - 1] == this.mcJob.currentFrame)
         {
            return;
         }
         this._taskHelper.lockScreen(true);
         this.mcJob.addFrameScript(this.Jod_Frame[this.selectedId - 1] - 1,function():*
         {
            mcJob.stop();
            mcJob.addFrameScript(Jod_Frame[selectedId - 1] - 1,null);
            _taskHelper.lockScreen(false);
            var _loc1_:int = 1;
            while(_loc1_ <= Jod_Frame.length)
            {
               if(_loc1_ == selectedId)
               {
                  MovieClip(mcJob["job_" + _loc1_]).gotoAndStop(2);
               }
               else
               {
                  MovieClip(mcJob["job_" + _loc1_]).gotoAndStop(1);
               }
               _loc1_++;
            }
         });
         this.mcJob.gotoAndPlay((this.Jod_Frame[this.selectedId - 1] - 5 + 24) % 24);
      }
      
      private function loadAllPetIcon() : void
      {
         var info:RecommandPetInfo = null;
         var scale:Number = NaN;
         var mcJobDesc:MovieClip = null;
         info = this._recommandStrongestPet[this.selectedId - 1];
         this.txtDesc.text = info.jobDesc;
         if(this.selectedId == 8)
         {
            this.mcPetIcon.gotoAndStop(2);
            scale = 1.3;
         }
         else if(this.selectedId == 9)
         {
            this.mcPetIcon.gotoAndStop(3);
            scale = 1.3;
         }
         else
         {
            this.mcPetIcon.gotoAndStop(1);
            mcJobDesc = this.mcPetIcon["mcJobDesc"];
            mcJobDesc.gotoAndStop(this.selectedId);
            scale = 1.1;
         }
         ServiceContainer.instance.tryGetService(IPetIcon,function onGetService(param1:IPetIcon, param2:Object):void
         {
            var service:IPetIcon = param1;
            var params:Object = param2;
            ServiceContainer.instance.tryGetService(IPetDictionaryDataService,function(param1:IPetDictionaryDataService, param2:*):void
            {
               var _loc4_:Sprite = null;
               var _loc5_:PetIconContainer = null;
               var _loc6_:int = 0;
               var _loc3_:int = 0;
               while(_loc3_ < 8)
               {
                  if(_loc3_ == 0)
                  {
                     _loc4_ = mcPetIcon["item"]["container"];
                     DisplayUtil.clearContainer(_loc4_);
                  }
                  else
                  {
                     _loc4_ = mcPetIcon["container_" + _loc3_];
                     DisplayUtil.clearContainer(_loc4_);
                  }
                  if(_loc3_ < info.petRaceIds.length)
                  {
                     _loc6_ = int(info.petRaceIds[_loc3_]);
                     SimpleButton(mcPetIcon["btnGet_" + _loc3_]).visible = checkCanShowPet(_loc6_);
                     if(_loc3_ == 0)
                     {
                        _loc5_ = service.getPetIcon(_loc6_,PetIconType.LARGE,0,0,false);
                        _loc4_.addChild(_loc5_);
                        _loc5_.addEventListener(PetIconEvent.ON_ICON_LOADED,onIconLoaded);
                        _loc5_.startLoad();
                        TipsManager.getInstance().removeTips(mcPetIcon["Showtips"]);
                        TipsManager.getInstance().addTips(mcPetIcon["Showtips"],param1.getDataItemByRaceId(_loc6_).orgName);
                     }
                     else
                     {
                        _loc5_ = service.getPetIcon(_loc6_,PetIconType.FANG);
                        _loc4_.addChild(_loc5_);
                        _loc5_.scaleX = scale;
                        _loc5_.scaleY = scale;
                        TipsManager.getInstance().removeTips(_loc5_);
                        TipsManager.getInstance().addTips(_loc5_,param1.getDataItemByRaceId(_loc6_).orgName);
                     }
                  }
                  _loc3_++;
               }
            });
         });
      }
      
      private function onIconLoaded(param1:PetIconEvent) : void
      {
         var _loc3_:Number = NaN;
         var _loc2_:PetIconContainer = param1.currentTarget as PetIconContainer;
         _loc2_.removeEventListener(PetIconEvent.ON_ICON_LOADED,this.onIconLoaded);
         if(_loc2_.height > this.MAX_HEIGHT || _loc2_.width > this.MAX_WIDTH)
         {
            if(_loc2_.height > this.MAX_HEIGHT)
            {
               _loc3_ = this.MAX_HEIGHT / _loc2_.height;
               _loc2_.scaleX = _loc3_;
               _loc2_.scaleY = _loc3_;
            }
            if(_loc2_.width > this.MAX_WIDTH)
            {
               _loc3_ = this.MAX_WIDTH / _loc2_.width;
               _loc2_.scaleX = _loc3_;
               _loc2_.scaleY = _loc3_;
            }
         }
         else if(this.selectedId == 8)
         {
            _loc2_.scaleX = 0.7;
            _loc2_.scaleY = 0.7;
         }
         else
         {
            _loc2_.scaleX = 0.6;
            _loc2_.scaleY = 0.6;
         }
      }
      
      private function onClickHowToGet(param1:String) : void
      {
         var raceId:int = 0;
         var info:RecommandPetInfo = null;
         var targetName:String = param1;
         var idx:int = int(targetName.split("_")[1]);
         if(this._selectTabId == 0)
         {
            info = this._recommandStrongestPet[this.selectedId - 1];
            if(idx >= info.petRaceIds.length)
            {
               return;
            }
            raceId = int(info.petRaceIds[idx]);
         }
         else
         {
            raceId = int(this._petRaceId[idx]);
            if(raceId == 0)
            {
               return;
            }
         }
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IGodAttributes,function(param1:IGodAttributes, param2:*):*
         {
            var _loc4_:Array = null;
            var _loc5_:GodAttributesData = null;
            ProgressFullSprite.close();
            var _loc3_:GodAttributesData = param1.getGodAttributesData(raceId);
            if(_loc3_ != null)
            {
               new PetHowToGetPanel2(raceId,_loc3_.targetRaceId).show();
            }
            else
            {
               _loc4_ = param1.getAllGodAttributesDatas();
               for each(_loc5_ in _loc4_)
               {
                  if(_loc5_.targetRaceId == raceId)
                  {
                     new PetHowToGetPanel2(_loc5_.sourceRaceId,raceId).show();
                     return;
                  }
               }
               new PetHowToGetPanel(raceId).show();
            }
         });
      }
      
      private function onDetail(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.split("_")[1]);
         var _loc3_:RecommandPetInfo = this._recommandStrongestPet[this.selectedId - 1];
         if(_loc2_ >= _loc3_.petRaceIds.length)
         {
            return;
         }
         var _loc4_:int = int(_loc3_.petRaceIds[_loc2_]);
         new RecommandCallMaster(_loc4_).show();
      }
      
      private function onClickJob(param1:String) : void
      {
         var _loc2_:int = int(param1.split("_")[1]);
         if(_loc2_ == this.selectedId)
         {
            return;
         }
         MovieClip(this.mcJob["job_" + this.selectedId]).gotoAndStop(1);
         this.selectedId = _loc2_;
         this.refreshJob();
         this.loadAllPetIcon();
      }
      
      private function checkCanShowPet(param1:int) : Boolean
      {
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc2_:String = ConfigReader.instance.bxmlDoc.limitdatepet;
         if(!StringUtil.isNullOrEmpty(_loc2_))
         {
            _loc3_ = _loc2_.split("#");
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_.split("|");
               _loc6_ = int(_loc5_[0]);
               _loc7_ = _loc5_[1];
               if(_loc6_ == param1)
               {
                  return DateUtil.getServerTimeInMS() >= DateUtil.parseDate(_loc7_).time;
               }
            }
         }
         return true;
      }
   }
}

