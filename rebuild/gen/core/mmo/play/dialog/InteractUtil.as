// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.text.TextField;
   import mmo.common.DateUtil;
   import mmo.common.EventBinder;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetStarGod;
   import mmo.interfaces.petmarket.IPetMarketService;
   import mmo.interfaces.petpark.IPetParkService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskPanelService;
   import mmo.interfaces.team.ITeamService;
   import mmo.play.scene.SceneManager;
   import mmo.region.Translator;
   
   public class InteractUtil
   {
      
      private static const BUY_SUIT_PREFIX:String = "btnSuitBuy_";
      
      private static const BUY_CLOTHES_PREFIX:String = "btnBuy_1_";
      
      public function InteractUtil()
      {
         super();
      }
      
      public static function showBuySingleMaterialPanel(param1:int, param2:int) : void
      {
         var _loc3_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc3_.showBuySingleMaterialPanel(param1,param2);
      }
      
      public static function enterUserFarm() : void
      {
         if(SceneManager.getInstance().loadedSceneInfo.inFarm && SceneManager.getInstance().loadedSceneInfo.inMyFarm)
         {
            return;
         }
         ProgressFullSprite.show(false);
         ServiceContainer.instance.tryGetService(IFarmService,function onGetService(param1:IFarmService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.enterFarm(UserInfo.userName);
         });
      }
      
      public static function loadUserHouse() : void
      {
         ProgressFullSprite.show(false);
         ServiceContainer.instance.tryGetService(IHouseService,function onGetService(param1:IHouseService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.loadHouse(UserInfo.userName);
         });
      }
      
      public static function showTaskPanel() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(ITaskPanelService,function(param1:ITaskPanelService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      public static function goToVip() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:*):void
         {
            ProgressFullSprite.close();
            param1.goToVip();
         });
      }
      
      public static function goToAoBi() : void
      {
         var _loc1_:String = "http://pay.100bt.com/balance/weixin.jsp";
         var _loc2_:URLRequest = new URLRequest(_loc1_);
         navigateToURL(_loc2_,"_blank");
      }
      
      public static function showRmbShop() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService("RmbShoppingMallService",function(param1:IShowPanel, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      public static function getService(param1:String) : void
      {
         var serviceName:String;
         var values:Array = null;
         var extParamsName:String = null;
         var functionName:String = null;
         var targetName:String = param1;
         values = targetName.split("_");
         extParamsName = values[3];
         if(extParamsName == "clearAll")
         {
            ModalDialogManager.getInstance().clearAll();
         }
         serviceName = values[1];
         functionName = values[2];
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Function = param1[functionName] as Function;
            var _loc4_:Array = [];
            if(extParamsName == "clearAll")
            {
               _loc4_ = values.concat().splice(4,values.length - 1);
            }
            else
            {
               _loc4_ = values.concat().splice(3,values.length - 1);
            }
            _loc3_.apply(null,_loc4_);
         });
      }
      
      public static function jumpScene(param1:String) : void
      {
         var ih:IInteractHelper = null;
         var teamSvc:ITeamService = null;
         var petparkservice:IPetParkService = null;
         var key:String = null;
         var sceneName:String = null;
         var jumpSceneName:String = param1;
         ModalDialogManager.getInstance().clearAll();
         if(jumpSceneName == "farm")
         {
            enterUserFarm();
         }
         else if(jumpSceneName == "home")
         {
            loadUserHouse();
         }
         else if(jumpSceneName == "fairy")
         {
            ModalDialogManager.getInstance().clearAll();
            ih = ServiceContainer.getService(IInteractHelper);
            ih.addGuideArrowByKey("heroisaland",true);
         }
         else if(jumpSceneName == "petmarket")
         {
            teamSvc = ServiceContainer.instance.getService(ITeamService);
            if(teamSvc.getMyTeam() != null)
            {
               NewDialog.showFailMessage("组队状态下不允许进入宠物市场！");
               return;
            }
            ProgressFullSprite.show(false);
            ServiceContainer.tryGetService(IPetMarketService,function(param1:IPetMarketService, param2:Object):*
            {
               ProgressFullSprite.close();
               param1.enter();
            });
         }
         else if(jumpSceneName == "petparkscene")
         {
            petparkservice = ServiceContainer.getService(IPetParkService) as IPetParkService;
            petparkservice.enterPetPark();
         }
         else if(jumpSceneName.split("_")[0] == "arrow")
         {
            key = jumpSceneName.split("_")[1];
            interactHelper.addGuideArrowByKey(key,true);
         }
         else
         {
            sceneName = jumpSceneName;
            SceneManager.getInstance().loadScene(sceneName);
         }
      }
      
      public static function regJumpScenceBtns(param1:Sprite, param2:String = "btnJumpScene_") : void
      {
         var res:Sprite = param1;
         var prefix:String = param2;
         new ClickHelper(res).regRegexFunc(prefix + "[A-z]*",function onClickArrow(param1:String):void
         {
            ModalDialogManager.getInstance().clearAll();
            var _loc2_:String = param1.split("_")[1];
            InteractUtil.jumpScene(_loc2_);
         });
      }
      
      public static function regArrowBtns(param1:Sprite) : void
      {
         var res:Sprite = param1;
         new ClickHelper(res).regRegexFunc("btnArrow_[A-z]*",function onClickArrow(param1:String):void
         {
            ModalDialogManager.getInstance().clearAll();
            var _loc2_:String = param1.split("_")[1];
            InteractUtil.addGuideArrowByKey(_loc2_);
         });
      }
      
      public static function regCommonEventClick(param1:Sprite) : void
      {
         var res:Sprite = param1;
         new ClickHelper(res).regRegexFunc("btnCEvent[A-z]",function onClickArrow(param1:String):void
         {
            param1 = param1.replace("btnCEvent","");
            InteractUtil.dispatchCommonEvent(param1);
         });
      }
      
      public static function regServiceClick(param1:Sprite) : void
      {
         var res:Sprite = param1;
         new ClickHelper(res).regRegexFunc("btnGetService_[A-z]+(_[0-9]+)*",function onClickGetService(param1:String):void
         {
            InteractUtil.getService(param1);
         });
      }
      
      public static function regNewActivityClick(param1:Sprite, param2:Boolean = false) : void
      {
         var newActivityService:INewActivityService = null;
         var res:Sprite = param1;
         var parseParams2Str:Boolean = param2;
         newActivityService = ServiceContainer.getService(INewActivityService);
         new ClickHelper(res).regRegexFunc("btnNewAct_[A-z]+(_[0-9]+)*",function onClickGetService(param1:String):void
         {
            var _loc4_:Object = null;
            var _loc5_:int = 0;
            if(param1.indexOf("_clearAll") >= 0)
            {
               ModalDialogManager.getInstance().clearAll();
               param1 = param1.replace("_clearAll","");
            }
            var _loc2_:Array = param1.split("_");
            var _loc3_:String = _loc2_[1];
            if(parseParams2Str)
            {
               _loc5_ = param1.indexOf(_loc3_) + _loc3_.length + 1;
               _loc4_ = param1.substring(_loc5_);
            }
            else
            {
               _loc4_ = {"params":_loc2_[2]};
            }
            newActivityService.loadAndInitNormalActivity(_loc2_[1],_loc4_);
         });
      }
      
      public static function addGuideArrowByKey(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc2_:INewActivityService = ServiceContainer.getService(INewActivityService);
         if(!_loc2_.checkHaveSceneEtKey(param1) && Boolean(_loc2_.hasActivityConfig(param1)))
         {
            ActUtil.toShowNewAct(param1);
            return;
         }
         var _loc3_:String = param1;
         var _loc4_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc4_.addGuideArrowByKey(_loc3_,true);
      }
      
      public static function dispatchCommonEvent(param1:String, param2:String = "btnCEvent") : void
      {
         if(param1.indexOf("btnCEvent") >= 0)
         {
            param1 = param1.replace("btnCEvent","");
         }
         if(param1.indexOf("_clearAll") >= 0)
         {
            ModalDialogManager.getInstance().clearAll();
            param1 = param1.replace("_clearAll","");
         }
         var _loc3_:Array = param1.split("_SPLIT_");
         var _loc4_:String = _loc3_[0];
         var _loc5_:String = _loc3_[1];
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(_loc4_,{"value":_loc5_}));
      }
      
      public static function hasSuit(param1:int) : Boolean
      {
         var _loc4_:int = 0;
         var _loc2_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         var _loc3_:ClothesSuit = _loc2_.getSuitDataById(param1);
         for each(_loc4_ in _loc3_.clothesList)
         {
            if(!_loc2_.hasMaterial(_loc4_))
            {
               return false;
            }
         }
         return true;
      }
      
      public static function buySuit(param1:int) : void
      {
         var _loc2_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         var _loc3_:ClothesSuit = _loc2_.getSuitDataById(param1);
         var _loc4_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc4_.showBuyMulClothMaterialPanel(_loc3_.clothesList);
      }
      
      public static function regSuitBuyClick(param1:Sprite, param2:Boolean) : void
      {
         var onSuitBuyClick:Function = null;
         var res:Sprite = param1;
         var checkAnti:Boolean = param2;
         onSuitBuyClick = function(param1:String):*
         {
            var _loc4_:IInteractHelper = null;
            if(checkAnti)
            {
               _loc4_ = ServiceContainer.getService(IInteractHelper);
               if(_loc4_.isVeryTiredWithTips())
               {
                  return;
               }
            }
            var _loc2_:Array = param1.split("_");
            var _loc3_:int = parseInt(_loc2_[1]);
            if(InteractUtil.hasSuit(_loc3_))
            {
               NewDialog.showFailMessage("你已经拥有这套衣服了！");
               return;
            }
            InteractUtil.buySuit(_loc3_);
         };
         new ClickHelper(res).regRegexFunc("btnSuitBuy_([0-9]+[_])*",onSuitBuyClick);
      }
      
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public static function get taskHelper() : ITaskHelper
      {
         return ServiceContainer.getService(ITaskHelper);
      }
      
      public static function getTotalDiamondNum() : int
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService);
         return _loc1_.getMoneyByMoneytpye(MoneyType.DIAMOND);
      }
      
      public static function getMoneyNum() : int
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService);
         return _loc1_.getMoneyByMoneytpye(MoneyType.NORMAL_JIN_BI);
      }
      
      public static function getItemNum(param1:int) : int
      {
         var _loc2_:IItemService = ServiceContainer.getService(IItemService);
         return _loc2_.getMyItemQuantityById(param1);
      }
      
      public static function getItemName(param1:int) : String
      {
         var _loc2_:IItemService = ServiceContainer.getService(IItemService);
         return _loc2_.getMaterialById(param1).name;
      }
      
      public static function getAlbumAvatarSprite(param1:String = null) : Sprite
      {
         var _loc2_:Sprite = null;
         var _loc3_:IAvatarService = ServiceContainer.getService(IAvatarService) as IAvatarService;
         var _loc4_:IAlbumAvatarProxy = _loc3_.getAlbumAvatarProxy(false);
         var _loc5_:AvatarInfo = null;
         if(param1 == null || param1 == "")
         {
            param1 = "6;7";
         }
         _loc5_ = new AvatarInfo();
         _loc5_.setAvatarInfoWithString(param1);
         _loc4_.setAvatarInfo(_loc5_);
         return _loc4_.getSprite();
      }
      
      public static function hasPetInBag(param1:int) : Boolean
      {
         var _loc4_:PetBriefInfo = null;
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getMyPets();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.id == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function getPetInBag(param1:int) : PetBriefInfo
      {
         var _loc4_:PetBriefInfo = null;
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getMyPets();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.id == param1)
            {
               return _loc4_;
            }
         }
         return null;
      }
      
      public static function hasPetInBagByRaceId(param1:int) : Boolean
      {
         var _loc4_:PetBriefInfo = null;
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getMyPets();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.raceId == param1)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function refreshBuyClothes(param1:Sprite, param2:Boolean = false) : void
      {
         var _loc6_:InteractiveObject = null;
         var _loc7_:String = null;
         var _loc8_:Sprite = null;
         var _loc9_:int = 0;
         var _loc10_:Sprite = null;
         var _loc11_:int = 0;
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         var _loc4_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         var _loc5_:int = 0;
         while(_loc5_ < param1.numChildren)
         {
            _loc6_ = param1.getChildAt(_loc5_) as InteractiveObject;
            if(_loc6_ != null)
            {
               _loc7_ = _loc6_.name;
               if(!(_loc7_.indexOf(BUY_SUIT_PREFIX) < 0 && _loc7_.indexOf(BUY_CLOTHES_PREFIX) < 0))
               {
                  if(_loc7_.indexOf(BUY_SUIT_PREFIX) >= 0)
                  {
                     _loc9_ = parseInt(_loc7_.split("_")[1]);
                     _loc8_ = param1.getChildByName("spHasGet_" + _loc9_) as Sprite;
                     if(InteractUtil.hasSuit(_loc9_))
                     {
                        if(_loc8_ != null)
                        {
                           _loc8_.visible = true;
                        }
                        if(param2)
                        {
                           _loc3_.applyGrayWithTips(_loc6_);
                        }
                        else
                        {
                           _loc6_.visible = false;
                        }
                     }
                     else
                     {
                        if(_loc8_ != null)
                        {
                           _loc8_.visible = false;
                        }
                        _loc6_.visible = true;
                     }
                  }
                  else if(_loc7_.indexOf(BUY_CLOTHES_PREFIX) >= 0)
                  {
                     _loc11_ = parseInt(_loc7_.split("_")[2]);
                     _loc10_ = param1.getChildByName("spHasGet_1_" + _loc11_) as Sprite;
                     if(_loc4_.hasMaterial(_loc11_))
                     {
                        if(_loc10_ != null)
                        {
                           _loc10_.visible = true;
                        }
                        if(param2)
                        {
                           _loc3_.applyGrayWithTips(_loc6_);
                        }
                        else
                        {
                           _loc6_.visible = false;
                        }
                     }
                     else
                     {
                        if(_loc10_ != null)
                        {
                           _loc10_.visible = false;
                        }
                        _loc6_.visible = true;
                     }
                  }
               }
            }
            _loc5_++;
         }
      }
      
      public static function reachMax(param1:UserMaterial) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         var _loc2_:IMaterialService = ServiceContainer.getMaterialService(param1.materialType);
         var _loc3_:int = int(_loc2_.getMaterialById(param1.materialId).maxQuantity);
         if(param1.quantity >= _loc3_)
         {
            return true;
         }
         return false;
      }
      
      public static function randomSort(param1:Object, param2:Object) : Number
      {
         return Math.random() > 0.5 ? 1 : -1;
      }
      
      public static function angleP(param1:Point, param2:Point) : Number
      {
         return Math.atan2(param2.y - param1.y,param2.x - param1.x) * 180 / Math.PI;
      }
      
      public static function isAllFullLevel(param1:int, param2:int) : Boolean
      {
         var _loc8_:int = 0;
         var _loc3_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc4_:Boolean = true;
         var _loc5_:PetBriefInfo = _loc3_.getPetByPetId(param1);
         var _loc6_:PetStarGod = _loc5_.starGod;
         var _loc7_:int = 0;
         while(_loc7_ < 3)
         {
            if(_loc7_ < _loc6_.slots.length)
            {
               if(_loc6_.slots[_loc7_].isAvalible())
               {
                  _loc8_ = int(_loc6_.slots[_loc7_].level);
                  if(_loc8_ < param2)
                  {
                     _loc4_ = false;
                     break;
                  }
               }
            }
            _loc7_++;
         }
         return _loc4_;
      }
      
      public static function setText(param1:TextField, param2:*) : void
      {
         var _loc3_:String = null;
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            _loc3_ = "";
         }
         else if(param2 is String)
         {
            _loc3_ = param2;
         }
         else
         {
            _loc3_ = param2.toString();
         }
         param1.text = Translator.translate(_loc3_);
      }
      
      public static function setVisible(param1:DisplayObject, param2:Boolean) : void
      {
         if(Boolean(param1))
         {
            param1.visible = param2;
         }
      }
      
      public static function setUnregularProgressBar(param1:MovieClip, param2:Number, param3:Array, param4:Array) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         if(param1 == null)
         {
            return;
         }
         if(param3 == null || param3.length == 0)
         {
            return;
         }
         if(param4 == null || param4.length == 0)
         {
            return;
         }
         if(param2 < 0)
         {
            param2 = 0;
         }
         if(param2 > param3[param3.length - 1])
         {
            param2 = Number(param3[param3.length - 1]);
         }
         var _loc5_:int = 0;
         while(_loc5_ < param3.length)
         {
            if(param2 <= param3[_loc5_])
            {
               if(_loc5_ == 0)
               {
                  _loc6_ = 0;
                  _loc7_ = 1;
               }
               else
               {
                  _loc6_ = int(param3[_loc5_ - 1]);
                  _loc7_ = int(param4[_loc5_ - 1]);
               }
               _loc8_ = _loc7_ + int((param2 - _loc6_) / (param3[_loc5_] - _loc6_) * (param4[_loc5_] - _loc7_));
               param1.gotoAndStop(_loc8_);
               break;
            }
            _loc5_++;
         }
      }
      
      public static function get interactHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      public static function downloadServices2Arr(param1:Array, param2:Function) : void
      {
         var downloadServiceNum:int = 0;
         var semaphore:int = 0;
         var i:int = 0;
         var servicesArr:Array = param1;
         var callback:Function = param2;
         var checkAllDownloaded:Function = function():void
         {
            ++semaphore;
            if(semaphore >= downloadServiceNum)
            {
               InteractUtil.applyCallback(callback);
            }
         };
         downloadServiceNum = int(servicesArr.length);
         semaphore = 0;
         if(downloadServiceNum == 0)
         {
            InteractUtil.applyCallback(callback);
         }
         else
         {
            i = 0;
            while(i < downloadServiceNum)
            {
               ServiceContainer.tryGetService(servicesArr[i],function(param1:*, param2:Object):void
               {
                  servicesArr[param2.index] = param1;
                  checkAllDownloaded();
               },null,{"index":i});
               i++;
            }
         }
      }
      
      public static function handleAoqiNormalStr(param1:String) : void
      {
         var _loc5_:INewActivityService = null;
         var _loc6_:Array = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            return;
         }
         var _loc2_:Array = param1.split("_");
         var _loc3_:String = _loc2_[0];
         var _loc4_:String = _loc2_[1];
         switch(_loc3_)
         {
            case "btnService":
            case "btnGetService":
               InteractUtil.getService(param1);
               break;
            case "btnCEvent":
               param1 = param1.replace("_","");
               InteractUtil.dispatchCommonEvent(param1);
               break;
            case "btnJumpScene":
               InteractUtil.jumpScene(_loc4_);
               break;
            case "btnArrow":
               InteractUtil.addGuideArrowByKey(_loc4_);
               break;
            case "btnNewAct":
               _loc5_ = ServiceContainer.getService(INewActivityService);
               _loc6_ = _loc2_.concat().splice(2);
               _loc5_.loadAndInitNormalActivity(_loc4_,_loc6_.join("_"));
         }
      }
      
      public static function setClickTipsState(param1:DisplayObject, param2:DisplayObject, param3:String, param4:int = 0) : void
      {
         var shareObjectKey:String = null;
         var eventBinder:EventBinder = null;
         var target:DisplayObject = param1;
         var tips:DisplayObject = param2;
         var key:String = param3;
         var type:int = param4;
         if(target == null || tips == null)
         {
            return;
         }
         shareObjectKey = key;
         if(type == 1)
         {
            shareObjectKey += "-" + DateUtil.formatDateYMD(DateUtil.getServerTime());
         }
         else if(type == 2)
         {
            shareObjectKey += "-" + LocalStore.getWeeklyVersion();
         }
         if(LocalStore.getValue(shareObjectKey,UserInfo.userName) == true)
         {
            tips.visible = false;
         }
         else
         {
            eventBinder = new EventBinder(target);
            eventBinder.bind(target,MouseEvent.CLICK,function(param1:MouseEvent):void
            {
               LocalStore.setValue(shareObjectKey,true,UserInfo.userName);
               tips.visible = false;
               eventBinder.unBindAll();
            });
         }
      }
      
      public static function getProgressShowValue(param1:Array, param2:Array, param3:Number) : Number
      {
         var _loc7_:* = undefined;
         var _loc4_:* = 0;
         var _loc5_:* = param1.length - 1;
         while(_loc5_ >= 0)
         {
            _loc7_ = param1[_loc5_];
            if(param3 >= _loc7_)
            {
               _loc4_ = _loc5_;
               break;
            }
            _loc5_--;
         }
         if(_loc4_ == param1.length - 1 || _loc4_ == 0)
         {
            return param2[_loc4_];
         }
         var _loc6_:* = (param3 - param1[_loc4_]) / (param1[_loc4_ + 1] - param1[_loc4_]);
         return (param2[_loc4_ + 1] - param2[_loc4_]) * _loc6_ + param2[_loc4_];
      }
   }
}

