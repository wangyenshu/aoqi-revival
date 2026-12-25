// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the live panels scale themselves from the live design size (LoaderContainer.designWidth, designHeight: 1136×640) to the stage; the 2014 loader has neither, and its stage is the design (960×560); the later 农场 activity (farmv2, which the later 小屋's door opens) is the farm of 2014 (mmo.revival.Revival2014Farm).
package mmo.common.helper
{
   import com.adobe.utils.StringUtil;
   import mmo.revival.Revival2014Farm;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.event.GTouchEvent;
   import com.greensock.TweenLite;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.FrameLabel;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.Loading;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loop.LoopIconUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.common.utils.tips.TipsType;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.avatar.SkinPosInfo;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.commonhud.CommonHUDEvent;
   import mmo.interfaces.commonhud.CommonHUDEventDispatcher;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.loader.Loader;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.play.globalfunctions.forSvc;
   
   internal class InnerActPartOther
   {
      
      public function InnerActPartOther()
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
      
      private static function getService(param1:*) : *
      {
         return ServiceContainer.getService(param1);
      }
      
      public static function showNpcTalkWithSkipAndEndCallback(param1:XML, param2:int = 0, param3:Function = null, param4:Boolean = false) : void
      {
         var npcSerivce:INpcService = null;
         var onTalkEnd:Function = null;
         var content:XML = param1;
         var npcId:int = param2;
         var callback:Function = param3;
         var canSkip:Boolean = param4;
         onTalkEnd = function(param1:NpcServiceEvent):void
         {
            var evt:NpcServiceEvent = param1;
            npcSerivce.removeEventListener(NpcServiceEvent.ON_END_NPC_TALK,onTalkEnd);
            lockScreen(true);
            TweenLite.delayedCall(0.3,function():*
            {
               lockScreen(false);
               applyCallback(callback);
            });
         };
         npcSerivce = ServiceContainer.getService(INpcService);
         npcSerivce.showNpcPanelFreelyByXml(content,npcId,1,false,0,canSkip);
         npcSerivce.addEventListener(NpcServiceEvent.ON_END_NPC_TALK,onTalkEnd);
      }
      
      public static function showNpcFreeTalk(param1:XML, param2:int = 0, param3:String = "", param4:Function = null) : void
      {
         var onTaskAction:Function = null;
         var content:XML = param1;
         var npcId:int = param2;
         var actionKey:String = param3;
         var callback:Function = param4;
         onTaskAction = function(param1:TaskEvent):void
         {
            var evt:TaskEvent = param1;
            if(!StringUtil.isNullOrEmpty(actionKey) && evt.params.action == actionKey)
            {
               TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_TASK_ACTION,onTaskAction);
               lockScreen(true);
               TweenLite.delayedCall(0.3,function():*
               {
                  lockScreen(false);
                  applyCallback(callback);
               });
            }
         };
         var npcSerivce:INpcService = ServiceContainer.getService(INpcService);
         npcSerivce.showNpcPanelFreelyByXml(content,npcId,1,false,0);
         if(!StringUtil.isNullOrEmpty(actionKey))
         {
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_TASK_ACTION,onTaskAction);
         }
      }
      
      public static function setAvartarByClothes(param1:*, param2:String, param3:* = null, param4:Boolean = true, param5:Boolean = false) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc6_:AvatarInfo = new AvatarInfo();
         _loc6_.setAvatarInfoWithString(param2);
         var _loc7_:IAvatarService = ServiceContainer.getService(IAvatarService);
         if(param5)
         {
            if(param1 is GComponent)
            {
               param1.addChild(new GObject(_loc7_.getHeadIconByAvtarInfo(_loc6_)));
            }
            else
            {
               param1.addChild(_loc7_.getHeadIconByAvtarInfo(_loc6_));
            }
            return;
         }
         var _loc8_:IAlbumAvatarProxy = _loc7_.getAlbumAvatarProxy();
         var _loc9_:Sprite = _loc8_.getSprite();
         if(param1 is GComponent)
         {
            param1.addChild(new GObject(_loc9_));
         }
         else
         {
            param1.addChild(_loc9_);
         }
         _loc8_.setAvatarInfoWithCustomParts(_loc6_,SkinPosInfo.XIAN_SHI__XING_XIANG_KA_ALL,param4);
      }
      
      public static function getProgressBarFrameByConfig(param1:Number, param2:Array, param3:Array) : int
      {
         if(param2 == null || param3 == null || param3.length == 0)
         {
            NewDialog.showMessage("arrayBarLvLimit跟arrayLvFrames不能为空");
            return 0;
         }
         if(param2.length != param3.length)
         {
            NewDialog.showMessage("arrayBarLvLimit跟arrayLvFrames长度不一致");
            return 0;
         }
         var _loc4_:int = 0;
         var _loc5_:int = int(param3[param3.length - 1]);
         var _loc6_:int = int(param2.length);
         var _loc7_:int = getNumberNearIndexInArray(param1,param2);
         if(_loc7_ >= _loc6_ - 1)
         {
            return _loc5_;
         }
         var _loc8_:Number = 0;
         var _loc9_:int = 0;
         if(_loc7_ >= 0)
         {
            _loc8_ = Number(param2[_loc7_]);
            _loc9_ = int(param3[_loc7_]);
         }
         var _loc10_:Number = Number(param2[_loc7_ + 1]);
         var _loc11_:int = int(param3[_loc7_ + 1]);
         return int(_loc9_ + Math.floor((param1 - _loc8_) / (_loc10_ - _loc8_) * (_loc11_ - _loc9_)));
      }
      
      public static function getNumberNearIndexInArray(param1:Number, param2:Array) : int
      {
         if(param2 == null)
         {
            return 0;
         }
         var _loc3_:int = int(param2.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(param1 < param2[_loc4_])
            {
               return _loc4_ - 1;
            }
            _loc4_++;
         }
         return _loc3_ - 1;
      }
      
      public static function setProgressBar(param1:MovieClip, param2:Number, param3:Array, param4:Number = 0, param5:Number = -1, param6:String = "progress_") : void
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(param3 == null || param3.length == 0)
         {
            throw new Error("没有进度条");
         }
         if(param2 < 0)
         {
            param2 = 0;
         }
         if(param2 > param3[param3.length - 1])
         {
            if(param5 > 0)
            {
               _loc7_ = int(param3[param3.length - 1]);
               _loc8_ = getFrameByLabel(param1,param6 + (param3.length - 1));
               _loc9_ = _loc8_ + int((param2 - _loc7_) / (param5 - _loc7_) * (param1.totalFrames - _loc8_));
               param1.gotoAndStop(_loc9_);
            }
            else
            {
               param1.gotoAndStop(param1.totalFrames);
            }
            return;
         }
         var _loc10_:int = 0;
         while(_loc10_ < param3.length)
         {
            if(param2 <= param3[_loc10_])
            {
               if(_loc10_ == 0)
               {
                  _loc7_ = param4;
                  _loc8_ = 1;
               }
               else
               {
                  _loc7_ = int(param3[_loc10_ - 1]);
                  _loc8_ = getFrameByLabel(param1,"progress_" + (_loc10_ - 1));
               }
               _loc9_ = _loc8_ + int((param2 - _loc7_) / (param3[_loc10_] - _loc7_) * (getFrameByLabel(param1,"progress_" + _loc10_) - _loc8_));
               param1.gotoAndStop(_loc9_);
               break;
            }
            _loc10_++;
         }
      }
      
      public static function getFrameByLabel(param1:MovieClip, param2:String) : int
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
      
      public static function addSuitPartTipsFairy(param1:*, param2:int, param3:int) : void
      {
         var url:String = null;
         var cls:String = null;
         var content:* = param1;
         var clothId:int = param2;
         var suitId:int = param3;
         url = StringUtil.format("skintips/suit%d/suit%d.fui",suitId,suitId);
         cls = "Tips";
         Loading.show();
         Loader.load(url,function():*
         {
            var SCALE:Number;
            var clothesSuit:ClothesSuit;
            var x:Number;
            var y:Number;
            var afterShown:Function;
            var gCom:GComponent = null;
            var onClick:Function = null;
            var onRemove:Function = null;
            Loading.close();
            gCom = Loader.createObject(url,cls).asCom;
            SCALE = LoaderContainer.stageHeight / LoaderContainer.stageHeight;
            gCom.scaleX = gCom.scaleY = SCALE;
            clothesSuit = forSvc(IClothesService).getSuitDataById(suitId);
            gCom.getChild("mcParts").asCom.getController("vs").selectedIndex = clothesSuit.clothesList.indexOf(clothId);
            x = (LoaderContainer.stageWidth - gCom.width * SCALE) / 2;
            y = (LoaderContainer.stageHeight - gCom.height * SCALE) / 2;
            onClick = function(param1:GTouchEvent):void
            {
               var _loc2_:* = GObject.cast(param1.realTarget);
               var _loc3_:String = _loc2_.name;
               ClickEffectHelper.canHandle(_loc3_) && ClickEffectHelper.doAuto(_loc3_);
            };
            onRemove = function(param1:Event):void
            {
               gCom.removeEventListener(Event.REMOVED_FROM_STAGE,onRemove);
               gCom.removeEventListener(GTouchEvent.CLICK,onClick);
            };
            afterShown = function():void
            {
               gCom.addEventListener(Event.REMOVED_FROM_STAGE,onRemove);
               gCom.addEventListener(GTouchEvent.CLICK,onClick);
            };
            TipsManager.getInstance().addFocusedArtTips(content,gCom.displayObject as InteractiveObject,0,TipsType.NORMAL,false,new Point(x,y),afterShown);
         },null,null,SceneDomain.domain);
      }
      
      public static function invokeHudIcon(param1:String, param2:Function, param3:Boolean) : void
      {
         var key:String = param1;
         var callback:Function = param2;
         var needAdd:Boolean = param3;
         forSvc(ICommonHud,function(param1:ICommonHud):*
         {
            var ced:CommonHUDEventDispatcher = null;
            var onAddedHudIcon:Function = null;
            var commonHud:ICommonHud = param1;
            onAddedHudIcon = function(param1:CommonHUDEvent):void
            {
               if(param1.params["k"] != key)
               {
                  return;
               }
               ced.removeEventListener(CommonHUDEvent.ADDED_HUD_ICON,onAddedHudIcon);
               collectIcon(commonHud.getHudIcon(key));
            };
            var collectIcon:Function = function(param1:MovieClip):void
            {
               var _loc3_:DisplayObject = null;
               var _loc2_:int = 0;
               while(_loc2_ < param1.numChildren)
               {
                  _loc3_ = param1.getChildAt(_loc2_);
                  if(_loc3_ != null && _loc3_ is DisplayObjectContainer)
                  {
                     if(callback.length == 1)
                     {
                        callback(_loc3_);
                     }
                     else
                     {
                        if(callback.length != 2)
                        {
                           throw new Error("Invalid callback params length: " + callback.length);
                        }
                        callback(_loc3_,commonHud);
                     }
                     break;
                  }
                  _loc2_++;
               }
            };
            ced = CommonHUDEventDispatcher.instance;
            if(!needAdd)
            {
               if(commonHud.getHudIcon(key) != null)
               {
                  collectIcon(commonHud.getHudIcon(key));
                  return;
               }
            }
            ced.addEventListener(CommonHUDEvent.ADDED_HUD_ICON,onAddedHudIcon);
            if(needAdd)
            {
               commonHud.addHudIcon(key);
            }
         },false);
      }
      
      public static function isDebug() : Boolean
      {
         return ConfigReader.instance.debug;
      }
      
      public static function actIsOnline(param1:String) : Boolean
      {
         var _loc2_:INewActivityService = ServiceContainer.getService(INewActivityService);
         return _loc2_.hasActivityConfig(param1);
      }
      
      public static function toShowNewAct(param1:String, param2:Object = "showMainPanel") : void
      {
         var _loc3_:INewActivityService = ServiceContainer.getService(INewActivityService);
         if(param1 == "farmv2")
         {
            // REVIVAL: the later 农场 activity is the farm of 2014 (farm/farmservice): the 小屋's door
            Revival2014Farm.enter();
            return;
         }
         if(!actIsOnline(param1))
         {
            if(InnerActPartOther.isDebug())
            {
               NewDialog.showFailMessage("活动已结束【" + param1 + "】");
            }
            else
            {
               NewDialog.showFailMessage("活动已结束");
            }
         }
         else
         {
            _loc3_.loadAndInitNormalActivity(param1,param2);
         }
      }
      
      public static function showSkinShare(param1:int, param2:Function = null) : void
      {
         var _loc3_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         _loc3_.showSkinSharePanel(param1,null,param2);
      }
      
      public static function showPetEvoPanelByRaceId(param1:int, param2:Function = null, param3:Boolean = false, param4:Boolean = false, param5:Object = null) : void
      {
         IPetDataService(InnerActPartOther.getService(IPetDataService)).showPetEvoPanelByRaceId(param1,param2,param3,param4,param5);
      }
      
      public static function showGeneralRewardsNChoose1(param1:Array, param2:Boolean = false, param3:Function = null, param4:Function = null, param5:Function = null, param6:Array = null, param7:Function = null) : void
      {
         if(!param2)
         {
            if(param6 == null)
            {
               param6 = [];
            }
            toShowNewAct("generalrewardsnchoose1",{
               "action":"showMainPanel",
               "reward":param1,
               "callback":param3,
               "evoCallback":param4,
               "effectCallback":param5,
               "gainedIds":param6,
               "cancelCallback":param7
            });
         }
         else
         {
            toShowNewAct("generalrewardsnchoose1",{
               "action":"showPreviewPanel",
               "reward":param1,
               "callback":param3,
               "evoCallback":param4,
               "effectCallback":param5
            });
         }
      }
      
      public static function showRewardPetListOrPreView(param1:ActReward, param2:Function = null) : void
      {
         var reward:ActReward = param1;
         var reshowSelfCallBack:Function = param2;
         if(reward == null)
         {
            return;
         }
         if(reward.isTypeFusion)
         {
            InnerActPartOther.preViewNChoosePrize(reward,reshowSelfCallBack);
            return;
         }
         if(reward.isTypeStrengthen)
         {
            ServiceContainer.tryGetService(IStrengthenComboService,function(param1:IStrengthenComboService, param2:Object):void
            {
               param1.showPetList(reward.filter);
            });
         }
      }
      
      public static function addRewardIcon(param1:GComponent, param2:ActReward, param3:Number = -1, param4:Boolean = false) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:ActReward = null;
         if(param1 == null || param2 == null)
         {
            return;
         }
         if(param3 > 0)
         {
            _loc5_ = param3;
         }
         else
         {
            _loc5_ = Number(param1.width);
         }
         var _loc7_:Array = [];
         var _loc8_:Array = [];
         var _loc9_:int = 0;
         while(_loc9_ < param2.possessedRewards.length)
         {
            _loc6_ = param2.possessedRewards[_loc9_];
            if(_loc6_ != null)
            {
               if(_loc6_.isTypePet)
               {
                  _loc7_.push(_loc6_.getPetPrize().raceId);
               }
               else if(_loc6_.isTypeItem)
               {
                  _loc8_.push(_loc6_.rewardParams);
               }
            }
            _loc9_++;
         }
         if(_loc7_.length > 1)
         {
            LoopIconUtil.setPetIconLoop(param1,_loc7_,_loc5_);
         }
         else if(param4 && _loc8_.length > 1)
         {
            LoopIconUtil.setIconLoop(param1,_loc8_,_loc5_);
         }
         else
         {
            param2.addMaterialContent(param1,_loc5_);
         }
      }
      
      public static function preViewNChoosePrize(param1:ActReward, param2:Function) : void
      {
         var reward:ActReward = param1;
         var reshowSelfCallBack:Function = param2;
         if(!reward.isTypeFusion)
         {
            return;
         }
         InnerActPartOther.showGeneralRewardsNChoose1(reward.possessedRewards.map(InnerActPartOther.convertRewardToStd),true,null,function(param1:Object, param2:Function = null):void
         {
            tryEvoSubPetPrize(reward,param1,param2);
         },function():*
         {
            applyCallback(reshowSelfCallBack);
         });
      }
      
      public static function selectNChoosePrize(param1:ActReward, param2:Function, param3:Function) : void
      {
         var reward:ActReward = param1;
         var selectCallBack:Function = param2;
         var reshowSelfCallBack:Function = param3;
         if(!reward.isTypeFusion)
         {
            return;
         }
         InnerActPartOther.showGeneralRewardsNChoose1(reward.possessedRewards.map(InnerActPartOther.convertRewardToStd),false,function(param1:Object):*
         {
            var _loc2_:int = parseInt(param1["serverIndex"]);
            var _loc3_:Function = param1["callback"];
            applyCallback(_loc3_);
            applyCallback(selectCallBack,[_loc2_]);
         },function(param1:Object, param2:Function = null):void
         {
            tryEvoSubPetPrize(reward,param1,param2);
         },function():*
         {
            applyCallback(reshowSelfCallBack);
         });
      }
      
      public static function setGainNChooseSubPrize(param1:ActReward, param2:int) : void
      {
         if(!param1.isTypeFusion)
         {
            return;
         }
         var _loc3_:ActReward = param1.possessedRewards[param2];
         if(_loc3_ == null || !_loc3_.isTypePet)
         {
            return;
         }
         _loc3_.getPetPrize().markTurnState();
         if(_loc3_.getPetPrize().isSkin)
         {
            InnerActPartOther.showSkinShare(_loc3_.getPetPrize().raceId);
         }
      }
      
      private static function tryEvoSubPetPrize(param1:ActReward, param2:Object, param3:Function = null) : void
      {
         var reward:ActReward = param1;
         var objReward:Object = param2;
         var callbackAfterUpdated:Function = param3;
         InnerActPartOther.showPetEvoPanelByRaceId(parseInt(objReward["raceId"]),function():void
         {
            var _loc1_:int = parseInt(objReward["index"]);
            var _loc2_:ActReward = reward.possessedRewards[_loc1_];
            if(_loc2_ != null && _loc2_.isTypePet)
            {
               _loc2_.getPetPrize().setGain();
            }
            applyCallback(callbackAfterUpdated);
         });
      }
      
      private static function convertRewardToStd(param1:ActReward, param2:int, param3:Array) : Object
      {
         var _loc4_:String = null;
         var _loc5_:String = param1.rewardParams;
         if(param1.isTypePet)
         {
            if(param1.getPetPrize().isSkin)
            {
               _loc4_ = "PetSkin";
            }
            else if(param1.getPetPrize().isPetOpenType())
            {
               _loc4_ = "PetOpen";
            }
            else
            {
               _loc4_ = "PetGain";
            }
            _loc5_ = param1.getPetPrize().raceId.toString();
         }
         else if(param1.isTypeItem)
         {
            _loc4_ = "Material";
         }
         if(_loc4_ == null)
         {
            throw new Error("Can not detect rewardType.");
         }
         return {
            "index":param2,
            "serverIndex":param2,
            "basicDescription":param1.basicDescription,
            "rewardType":_loc4_,
            "rewardParams":_loc5_,
            "compensate":param1.isCompensation()
         };
      }
   }
}

