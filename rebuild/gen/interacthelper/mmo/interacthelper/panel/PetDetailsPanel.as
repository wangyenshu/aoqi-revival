// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.panel
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.ProgressFullSprite;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.interacthelper.AttrAndJobResTypes;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.interacthelper.SkillIconGroupTypes;
   import mmo.interfaces.npcbuddy.INpcBuddy;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetJob;
   import mmo.play.dialog.InteractUtil;
   import mmo.util.component.tabhost.TabHost;
   import mmo.util.component.tabhost.TabHostEvent;
   
   public class PetDetailsPanel
   {
      
      private static const URL_PET_ATRRIBUTE_RES:String = "interact/petattribute_res";
      
      private static const CLS_PET_ATRRIBUTE_RES:String = "mmo.interacthelper.RestraintTips_res";
      
      private static const CLS_PET_JOB_TIP_RES:String = "mmo.interacthelper.JobTips_res";
      
      private static const CLS_PET_MUTIL_JOB_TIP_RES:String = "mmo.interacthelper.MutilJobTips_res";
      
      private static const CLS_RACE_TYPE_RES:String = "mmo.interacthelper.racetype_res";
      
      private static const CLS_JOB_TYPE_RES:String = "mmo.interacthelper.jobtype_res";
      
      private static const SECONDARYJOB_2_TIP_FRAME:Object = {
         21:1,
         31:1,
         22:4,
         32:4,
         23:3,
         33:3,
         24:2,
         34:2
      };
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var _aliginType:int = 4;
      
      private var _res:Sprite;
      
      private var _raceIds:Array;
      
      private var _powers:Array = null;
      
      private var _tabHost:TabHost;
      
      private var _autogroupkillcontainerInitX:Number = 0;
      
      public function PetDetailsPanel(param1:int = 4)
      {
         super();
         this._aliginType = param1;
      }
      
      private function dispose() : void
      {
         if(this._tabHost != null)
         {
            this._tabHost.removeEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabHostChange);
            this._tabHost = null;
         }
      }
      
      public function showPanel(param1:String, param2:String, param3:int, param4:MovieClip, param5:Boolean) : void
      {
         var fileUrl:String = param1;
         var clsStr:String = param2;
         var raceId:int = param3;
         var panelRes:MovieClip = param4;
         var isNeedAddToStage:Boolean = param5;
         if(panelRes != null)
         {
            this.showHelper(panelRes,raceId,isNeedAddToStage);
            return;
         }
         LoadResUtil.downloadTempResHelper(fileUrl,clsStr,function(param1:MovieClip):*
         {
            showHelper(param1,raceId,isNeedAddToStage);
         });
      }
      
      private function showHelper(param1:Sprite, param2:int, param3:Boolean) : void
      {
         this.addPetDetails(param1,param2);
         this.addNpcBuddyGo(param1);
         if(param3)
         {
            this.addToStage(param1);
         }
      }
      
      public function addPetDetails(param1:*, param2:int, param3:Boolean = false, param4:Boolean = true) : void
      {
         var panel:* = param1;
         var raceId:int = param2;
         var isHideBase:Boolean = param3;
         var lockScreen:Boolean = param4;
         if(panel is Sprite)
         {
            this._res = panel;
         }
         TipsHelper.addSkillTipsInContainer(panel);
         this.loadDetailsRes(function(param1:MovieClip):*
         {
            updatePetDetails(panel,raceId,isHideBase);
         },true,lockScreen);
      }
      
      public function addPetDetailsByAttrAndJod(param1:Sprite, param2:int, param3:int, param4:int = 1, param5:int = 1) : void
      {
         var panel:Sprite = param1;
         var attrId:int = param2;
         var jobId:int = param3;
         var attrResType:int = param4;
         var jobResType:int = param5;
         this._res = panel;
         this.loadDetailsRes(function(param1:MovieClip):*
         {
            updatePetDetailsByAttrAndJob(panel,attrId,jobId,attrResType,jobResType);
         },false);
      }
      
      private function updatePetDetailsByAttrAndJob(param1:Sprite, param2:int, param3:int, param4:int = 1, param5:int = 1) : void
      {
         this.addAppAttributeById(param1["app1"],param2,param4);
         this.addAppJobById(param1["app2"],param3,param5);
      }
      
      private function addAppAttributeById(param1:MovieClip, param2:int, param3:int) : void
      {
         if(param1 == null)
         {
            return;
         }
         param1.gotoAndStop(1);
         var _loc4_:String = param3 == AttrAndJobResTypes.ATTR_NORMAL_WITH_BASE ? CLS_RACE_TYPE_RES : CLS_RACE_TYPE_RES + param3;
         var _loc5_:MovieClip = InstanceUtil.getInstance(_loc4_,ApplicationDomain.currentDomain);
         _loc5_.gotoAndStop(param2);
         DisplayUtil.clearContainer(param1);
         param1.addChild(_loc5_);
      }
      
      private function addAppJobById(param1:MovieClip, param2:int, param3:int) : void
      {
         if(param1 == null)
         {
            return;
         }
         param1.gotoAndStop(1);
         var _loc4_:String = param3 == AttrAndJobResTypes.JOB_NORMAL_WITH_BASE ? CLS_JOB_TYPE_RES : CLS_JOB_TYPE_RES + param3;
         var _loc5_:MovieClip = InstanceUtil.getInstance(_loc4_,ApplicationDomain.currentDomain);
         _loc5_.gotoAndStop(param2);
         DisplayUtil.clearContainer(param1);
         param1.addChild(_loc5_);
      }
      
      public function addTabPetDetails(param1:Sprite, param2:Array, param3:Array = null, param4:int = 1) : void
      {
         var spTabHost:Sprite;
         var panel:Sprite = param1;
         var raceIds:Array = param2;
         var powers:Array = param3;
         var firstTabIndex:int = param4;
         this._raceIds = raceIds;
         this._powers = powers;
         this._res = panel;
         spTabHost = this._res["spTabHost"];
         spTabHost = spTabHost == null ? panel : spTabHost;
         this._tabHost = new TabHost(spTabHost,raceIds.length);
         this._tabHost.addEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabHostChange);
         this._tabHost.setSelected(firstTabIndex);
         panel.addEventListener(Event.REMOVED_FROM_STAGE,function onRmoveFromStage(param1:Event):*
         {
            panel.removeEventListener(Event.REMOVED_FROM_STAGE,onRmoveFromStage);
            dispose();
         });
         this.addNpcBuddyGo(panel);
      }
      
      public function showTabPetDetailPanel(param1:String, param2:String, param3:Array, param4:Array = null, param5:int = 1) : void
      {
         var fileUrl:String = param1;
         var clsStr:String = param2;
         var raceIds:Array = param3;
         var powers:Array = param4;
         var firstTabIndex:int = param5;
         LoadResUtil.downloadTempResHelper(fileUrl,clsStr,function(param1:MovieClip):*
         {
            addTabPetDetails(param1,raceIds,powers,firstTabIndex);
            addToStage(param1);
         });
      }
      
      private function onTabHostChange(param1:TabHostEvent = null) : void
      {
         var _loc2_:int = int(this._tabHost.getSelected());
         var _loc3_:int = int(this._raceIds[_loc2_]);
         this.addPetDetails(this._res,_loc3_);
         this.udpateTabDetails(_loc2_);
      }
      
      private function udpateTabDetails(param1:int) : void
      {
         if(this._powers != null)
         {
            McDigitHelper.updateMcNum("pn",this._powers[param1],this._res);
         }
         var _loc2_:MovieClip = this._res["mcPetView"];
         if(_loc2_ != null)
         {
            _loc2_.gotoAndStop(param1 + 1);
            _loc2_.mouseEnabled = false;
            _loc2_.mouseChildren = false;
         }
         var _loc3_:MovieClip = this._res["mcSkillMovie"];
         if(_loc3_ != null)
         {
            _loc3_.gotoAndStop(param1 + 1);
            _loc3_.mouseEnabled = false;
            _loc3_.mouseChildren = false;
         }
      }
      
      private function updatePetDetails(param1:*, param2:int, param3:Boolean = false) : void
      {
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:Sprite = null;
         var _loc9_:IInteractHelper = null;
         var _loc4_:IPetDictionaryDataService = ServiceContainer.getService("PetDictionaryDataService") as IPetDictionaryDataService;
         var _loc5_:PetDictionaryDataItem = _loc4_.getDataItemByRaceId(param2 % 10000);
         if(_loc5_ == null)
         {
            throw new Error("找不到raceId对应PetDictionaryDataItem:" + param2);
         }
         if(param1 is GComponent)
         {
            _loc6_ = (param1 as GComponent).getChild("app1") as GComponent;
            _loc7_ = (param1 as GComponent).getChild("app2") as GComponent;
         }
         else
         {
            _loc6_ = param1["app1"];
            _loc7_ = param1["app2"];
         }
         this.addAppAttribute(_loc6_,_loc5_,param2,param3);
         this.addAppJob(_loc7_,_loc5_,param2);
         if(param1 is Sprite)
         {
            _loc8_ = param1["petSkills"];
            DisplayUtil.clearContainer(_loc8_);
            if(_loc8_ != null)
            {
               _loc9_ = ServiceContainer.getService(IInteractHelper);
               _loc9_.addNewSkillIcon(_loc8_,param2);
            }
            this.compatibleOldEdition(param1,param2,_loc5_);
         }
      }
      
      private function compatibleOldEdition(param1:Sprite, param2:int, param3:PetDictionaryDataItem) : void
      {
         var _loc4_:Sprite = param1["nskillcontainer"];
         var _loc5_:Sprite = param1["uskillcontainer"];
         var _loc6_:Sprite = param1["hsskillcontainer"];
         this.addSkillIcons(_loc4_,_loc5_,_loc6_,param2);
         var _loc7_:Sprite = param1["autogroupkillcontainer"];
         if(_loc7_ != null)
         {
            DisplayUtil.clearContainer(_loc7_);
            if(param3.heroSkillNo == 0)
            {
               _loc7_.x = this._autogroupkillcontainerInitX + 25 * _loc7_.scaleX;
               this.interactHelper.addGroupSkillIcon(_loc7_,param2,SkillIconGroupTypes.N_U_GROUP_TYPES,SkillIconGroupTypes.N_U_GAPS);
            }
            else
            {
               _loc7_.x = this._autogroupkillcontainerInitX;
               this.interactHelper.addGroupSkillIcon(_loc7_,param2,SkillIconGroupTypes.N_H_U_GROUP_TYPES,SkillIconGroupTypes.N_H_U_GROUP_GAPS);
            }
         }
         var _loc8_:Sprite = param1["groupkillcontainer"];
         this.addGroupSkill(_loc8_,param3,param2);
         var _loc9_:Sprite = param1.getChildByName("nskill") as Sprite;
         var _loc10_:Sprite = param1.getChildByName("uskill") as Sprite;
         var _loc11_:Sprite = param1["hsicon"];
         this.addSkillNameDescription(_loc9_,_loc10_,_loc11_,param3);
      }
      
      private function loadDetailsRes(param1:Function, param2:Boolean = true, param3:Boolean = true) : void
      {
         var callback:Function = param1;
         var isLoadRestraintTips:Boolean = param2;
         var lockScreen:Boolean = param3;
         if(lockScreen)
         {
            ProgressFullSprite.show(false);
         }
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var service:IBattleConfig = param1;
            var params:Object = param2;
            LoadResUtil.downloadResNoLockHelper(URL_PET_ATRRIBUTE_RES,CLS_JOB_TYPE_RES,function(param1:MovieClip):void
            {
               var res:MovieClip = param1;
               if(isLoadRestraintTips)
               {
                  LoadResUtil.downloadResNoLockHelper("interact/raceandjob_res",CLS_PET_ATRRIBUTE_RES,function(param1:MovieClip):void
                  {
                     if(lockScreen)
                     {
                        ProgressFullSprite.close();
                     }
                     callback.apply(null,[param1]);
                  });
               }
               else
               {
                  if(lockScreen)
                  {
                     ProgressFullSprite.close();
                  }
                  callback.apply(null,[res]);
               }
            });
         });
      }
      
      private function addToStage(param1:Sprite) : *
      {
         var clickHeper:ClickHelper;
         var closePanel:Function = null;
         var panel:Sprite = param1;
         closePanel = function():void
         {
            ModalDialogManager.getInstance().removeModalDialog(panel);
         };
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(panel,this._aliginType);
         clickHeper = new ClickHelper(panel);
         clickHeper.regClickFunc("btnOK",closePanel);
         clickHeper.regClickFunc("btnOk",closePanel);
         clickHeper.regClickFunc("btnCancel",closePanel);
         clickHeper.regClickFunc("btnClose",closePanel);
      }
      
      private function addNpcBuddyGo(param1:Sprite) : void
      {
         var onClick:Function = null;
         var panel:Sprite = param1;
         onClick = function(param1:MouseEvent):void
         {
            var _loc2_:String = param1.target.name;
            if(_loc2_.indexOf("btnGo") == -1)
            {
               return;
            }
            var _loc3_:int = parseInt(_loc2_.split("_")[1]);
            var _loc4_:INpcBuddy = ServiceContainer.getService(INpcBuddy) as INpcBuddy;
            _loc4_.enterStarNpcHouse(_loc3_);
         };
         InteractUtil.regArrowBtns(panel);
         panel.addEventListener(MouseEvent.CLICK,onClick);
         panel.addEventListener(Event.REMOVED_FROM_STAGE,function onRmoveFromStage(param1:Event):*
         {
            panel.removeEventListener(Event.REMOVED_FROM_STAGE,onRmoveFromStage);
            panel.removeEventListener(MouseEvent.CLICK,onClick);
         });
      }
      
      private function addAppAttribute(param1:*, param2:PetDictionaryDataItem, param3:int, param4:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(!(param1 is GComponent))
         {
            param1.gotoAndStop(1);
         }
         var _loc5_:MovieClip = InstanceUtil.getInstance(CLS_RACE_TYPE_RES,ApplicationDomain.currentDomain);
         PetDictionaryDataItem.handleMcRaceType(_loc5_,[param2.attribute1,param2.attribute2],param4);
         DisplayUtil.clearContainer(param1);
         if(param1 is GComponent)
         {
            param1.addChild(new GObject(_loc5_));
         }
         else
         {
            param1.addChild(_loc5_);
         }
         var _loc6_:MovieClip = InstanceUtil.getInstance(CLS_PET_ATRRIBUTE_RES,ApplicationDomain.currentDomain);
         _loc6_.gotoAndStop(PetDictionaryDataItem.getMainAttribute([param2.attribute1,param2.attribute2]));
         TipsManager.getInstance().addCustomTips(_loc5_,_loc6_);
      }
      
      private function addAppJob(param1:*, param2:PetDictionaryDataItem, param3:int) : void
      {
         var _loc9_:String = null;
         var _loc11_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(!(param1 is GComponent))
         {
            param1.gotoAndStop(1);
         }
         var _loc4_:MovieClip = InstanceUtil.getInstance(CLS_JOB_TYPE_RES,ApplicationDomain.currentDomain);
         _loc4_.gotoAndStop(param2.job);
         DisplayUtil.clearContainer(param1);
         if(param1 is GComponent)
         {
            param1.addChild(new GObject(_loc4_));
         }
         else
         {
            param1.addChild(_loc4_);
         }
         PetDictionaryDataItem.handleMcJobTypeByDataItem(_loc4_,param2);
         var _loc5_:Array = param2.jobs;
         var _loc6_:String = CLS_PET_JOB_TIP_RES;
         if(param2.job2 > 0)
         {
            _loc6_ = CLS_PET_MUTIL_JOB_TIP_RES;
         }
         var _loc7_:MovieClip = InstanceUtil.getInstance(_loc6_,ApplicationDomain.currentDomain);
         var _loc8_:Boolean = false;
         var _loc10_:int = 0;
         while(_loc10_ < _loc5_.length)
         {
            if(_loc7_["mcJob" + _loc10_])
            {
               _loc7_["mcJob" + _loc10_].gotoAndStop(1);
               _loc7_["mcJob" + _loc10_].visible = false;
               _loc9_ = param2.job2 > 0 ? PetJob.valueOfId(_loc5_[_loc10_]).nameS : "i" + _loc5_[_loc10_];
               if(this.hasJobFrame(_loc7_["mcJob" + _loc10_],_loc9_))
               {
                  _loc7_["mcJob" + _loc10_].gotoAndStop(_loc9_);
                  _loc7_["mcJob" + _loc10_].visible = true;
                  _loc8_ = true;
               }
            }
            _loc10_++;
         }
         if(_loc7_["mcFinal"])
         {
            _loc7_["mcFinal"].visible = false;
            _loc7_["mcFinal"].gotoAndStop(1);
            if(param2.job2 > 0)
            {
               _loc11_ = this.getFrame(_loc7_["mcFinal"],_loc5_);
               if(_loc11_ > 0)
               {
                  _loc7_["mcFinal"].visible = true;
                  _loc7_["mcFinal"].gotoAndStop(_loc11_);
               }
            }
         }
         if(_loc7_["mcJobSecondary"])
         {
            if(param2.secondaryJob > 0)
            {
               _loc7_["mcJobSecondary"].visible = true;
               if(this.hasJobFrame(_loc7_["mcJobSecondary"],"i" + param2.secondaryJob))
               {
                  _loc7_["mcJobSecondary"].gotoAndStop("i" + param2.secondaryJob);
                  _loc7_["mcJobSecondary"].visible = true;
               }
            }
            else
            {
               _loc7_["mcJobSecondary"].visible = false;
               _loc7_["mcJobSecondary"].gotoAndStop(1);
               _loc7_.removeChild(_loc7_["mcJobSecondary"]);
            }
         }
         if(_loc8_)
         {
            TipsManager.getInstance().addCustomTips(_loc4_,_loc7_);
         }
         else
         {
            TipsManager.getInstance().addTips(_loc4_,PetDictionaryDataItem.getJobDescById(param2.job));
         }
      }
      
      private function getFrame(param1:MovieClip, param2:Array) : int
      {
         var f:FrameLabel = null;
         var frameName:String = null;
         var tmp:Array = null;
         var match:Boolean = false;
         var str:String = null;
         var mc:MovieClip = param1;
         var jobs:Array = param2;
         var arr:Array = mc.currentLabels;
         var jobsNames:Array = jobs.map(function(param1:int, ... rest):String
         {
            return PetJob.valueOfId(param1).nameS;
         });
         var i:int = 0;
         while(i < arr.length)
         {
            f = arr[i];
            if(f.name.indexOf("j") == 0)
            {
               frameName = f.name.substr(1);
               tmp = frameName.split("_");
               if(tmp.length == jobsNames.length)
               {
                  match = true;
                  for each(str in jobsNames)
                  {
                     if(tmp.indexOf(str) < 0)
                     {
                        match = false;
                        break;
                     }
                  }
                  if(match)
                  {
                     return f.frame;
                  }
               }
            }
            i++;
         }
         return 0;
      }
      
      private function hasJobFrame(param1:MovieClip, param2:String) : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:FrameLabel = null;
         var _loc3_:Array = param1.currentLabels;
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_.name == param2)
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
      
      private function addSkillIcons(param1:Sprite, param2:Sprite, param3:Sprite, param4:int) : void
      {
         if(param1 != null)
         {
            DisplayUtil.clearContainer(param1);
            this.interactHelper.addSkillIcon(param1,param4,true);
         }
         if(param2 != null)
         {
            DisplayUtil.clearContainer(param2);
            this.interactHelper.addSkillIcon(param2,param4,false);
         }
         if(param3 != null)
         {
            DisplayUtil.clearContainer(param3);
            this.interactHelper.addGroupSkillIcon(param3,param4,[SkillIconGroupTypes.HERO_SKILL_ICON_TYPE],[0]);
         }
      }
      
      private function addGroupSkill(param1:Sprite, param2:PetDictionaryDataItem, param3:int) : void
      {
         if(param1 != null)
         {
            DisplayUtil.clearContainer(param1);
            if(param2.heroSkillNo == 0)
            {
               this.interactHelper.addGroupSkillIcon(param1,param3,SkillIconGroupTypes.N_U_GROUP_TYPES,SkillIconGroupTypes.N_U_GAPS);
            }
            else
            {
               this.interactHelper.addGroupSkillIcon(param1,param3,SkillIconGroupTypes.N_H_U_GROUP_TYPES,SkillIconGroupTypes.N_H_U_GROUP_GAPS);
            }
         }
      }
      
      private function addSkillNameDescription(param1:Sprite, param2:Sprite, param3:Sprite, param4:PetDictionaryDataItem) : void
      {
         var mcSkill0:Sprite = param1;
         var mcSkill1:Sprite = param2;
         var hsicon:Sprite = param3;
         var petDataItem:PetDictionaryDataItem = param4;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var _loc5_:SkillDefine = null;
            ProgressFullSprite.close();
            var _loc3_:SkillDefine = param1.getSkillDefineById(petDataItem.norSkillNo);
            var _loc4_:SkillDefine = param1.getSkillDefineById(petDataItem.ultSkillNo);
            if(mcSkill0 != null)
            {
               TipsManager.getInstance().addComplexTips(mcSkill0,_loc3_.name,_loc3_.description);
            }
            if(mcSkill1 != null)
            {
               TipsManager.getInstance().addComplexTips(mcSkill1,_loc4_.name,_loc4_.description);
            }
            if(hsicon != null)
            {
               _loc5_ = param1.getSkillDefineById(petDataItem.heroSkillNo);
               TipsManager.getInstance().addComplexTips(hsicon,_loc5_.name,_loc5_.description);
               TextField(hsicon["hsname"]).text = _loc5_.name;
            }
         });
      }
   }
}

