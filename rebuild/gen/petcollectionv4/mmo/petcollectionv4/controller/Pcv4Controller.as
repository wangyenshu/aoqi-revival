// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.controller
{
   import com.adobe.utils.StringUtil;
   import flash.desktop.Clipboard;
   import flash.desktop.ClipboardFormats;
   import mmo.common.AlignType;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.dialog.NewDialog;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.dt.mvc.Controller;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.multipleformpet.IMultipleFormPetService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.tiebaservice.ITiebaService;
   import mmo.petcollectionv4.model.IPcv4Model;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.model.Pcv4Model;
   import mmo.petcollectionv4.other.Pcv4Config;
   import mmo.petcollectionv4.other.Pcv4Const;
   import mmo.petcollectionv4.view.Pcv4MainPanel;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class Pcv4Controller extends Controller
   {
      
      private static var sInstance:Pcv4Controller = null;
      
      private var _model:Pcv4Model;
      
      private var _client:Pcv4Client;
      
      private var _sceneMgr:SceneManager;
      
      private var _modelInitializing:Boolean = false;
      
      private var _modelInitedCallbacks:Vector.<Function>;
      
      public function Pcv4Controller()
      {
         this._sceneMgr = SceneManager.getInstance();
         this._modelInitedCallbacks = new Vector.<Function>();
         super(Pcv4Config.url,Pcv4Config.cls);
         this._model = new Pcv4Model();
         this._client = new Pcv4Client();
         this._client.onRaceIdsAdded = function(param1:Object):*
         {
            if(_model.hasInited())
            {
               _model.addRaceIdsToHavingSet(param1["add"]);
            }
         };
         this._client.onRaceIdsRemoved = function(param1:Object):*
         {
            if(_model.hasInited())
            {
               _model.removeRaceIdsFromHavingSet(param1["dec"]);
            }
         };
         this._sceneMgr.addEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onDisposedScene);
      }
      
      public static function instance() : Pcv4Controller
      {
         if(sInstance == null)
         {
            sInstance = new Pcv4Controller();
         }
         return sInstance;
      }
      
      public static function release(param1:Boolean = false) : void
      {
         if(sInstance != null)
         {
            sInstance.releaseResources();
            if(!param1)
            {
               sInstance.dispose();
               sInstance = null;
            }
         }
      }
      
      private function onDisposedScene(param1:SceneManagerEvent) : void
      {
         release(true);
      }
      
      private function dispose() : void
      {
         this._sceneMgr.removeEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onDisposedScene);
         this._modelInitedCallbacks.length = 0;
         this._modelInitializing = false;
         if(Boolean(this._client))
         {
            this._client.dispose();
            this._client = null;
         }
         if(Boolean(this._model))
         {
            this._model.dispose();
            this._model = null;
         }
         this._sceneMgr = null;
      }
      
      public function init() : void
      {
      }
      
      public function ensureModelInited(param1:Function) : void
      {
         var dependentServices:Array;
         var callback:Function = param1;
         if(this._model.hasInited())
         {
            callback();
            return;
         }
         this._modelInitedCallbacks.push(callback);
         if(this._modelInitializing)
         {
            return;
         }
         this._modelInitializing = true;
         dependentServices = [IChangePetSkinService,IEquipment4PetService,ITiebaService,IBattleConfig,IMultipleFormPetService];
         forSvc(dependentServices,function():*
         {
            _client.getInfo(_model.init,function():*
            {
               while(_modelInitedCallbacks.length > 0)
               {
                  _modelInitedCallbacks.shift().apply();
               }
               _modelInitializing = false;
            });
         });
      }
      
      public function showMainPanelWithChecking(param1:int = 0) : void
      {
         var raceId:int = param1;
         this.ensureModelInited(function():*
         {
            var _loc1_:Pcv4Behalf = null;
            var _loc2_:Vector.<Pcv4Behalf> = null;
            var _loc3_:int = 0;
            if(raceId > 0)
            {
               _loc1_ = null;
               _loc2_ = _model.getPetBehalves();
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  if(_loc2_[_loc3_].raceId == raceId)
                  {
                     _loc1_ = _loc2_[_loc3_];
                     break;
                  }
                  _loc3_++;
               }
               showMainPanelByDirection(Pcv4Const.PAGE_PET,_loc1_);
            }
            else
            {
               showLast();
            }
         });
      }
      
      public function showPsychicsPanelWithChecking() : void
      {
         this.ensureModelInited(function():*
         {
            showMainPanelByDirection(Pcv4Const.PAGE_PSYCHICS);
         });
      }
      
      private function showLast() : void
      {
         var _loc1_:int = Boolean(LocalStore.getValue("petcollectionv4_phy",UserInfo.userName)) ? Pcv4Const.PAGE_PSYCHICS : Pcv4Const.PAGE_PET;
         this.showMainPanelByDirection(_loc1_);
      }
      
      public function showMainPanel() : void
      {
         this.showMainPanelByDirection(Pcv4Const.PAGE_PET);
      }
      
      private function showMainPanelByDirection(param1:int, param2:Pcv4Behalf = null) : void
      {
         new Pcv4MainPanel().setDirection(param1,param2).show(AlignType.FULL_SCREEN);
      }
      
      private function copySendPlaceInDebugDev(param1:String) : void
      {
         if(ConfigReader.isTesting)
         {
            Clipboard.generalClipboard.clear();
            Clipboard.generalClipboard.setData(ClipboardFormats.TEXT_FORMAT,param1);
         }
      }
      
      public function goToGetPet(param1:PetDictionaryDataItem, param2:String = null) : void
      {
         var sendPlace:String;
         var arr:Array;
         var keys:Array = null;
         var btnKeys:Array = null;
         var arrCopy:Array = null;
         var index:int = 0;
         var dicData:PetDictionaryDataItem = param1;
         var notOnlineMsg:String = param2;
         var isNotOnline:Function = function(param1:String, param2:String):Boolean
         {
            var _loc5_:XML = null;
            var _loc6_:ICommonHud = null;
            var _loc3_:Boolean = true;
            var _loc4_:INewActivityService = ServiceContainer.getService(INewActivityService);
            switch(param1)
            {
               case "arrow":
                  _loc5_ = ConfigReader.instance.arrowConfigObj[param2];
                  _loc3_ = Boolean(_loc4_.hasActivityConfig(param2)) || _loc5_ != null;
                  break;
               case "hud":
                  _loc6_ = ServiceContainer.getService(ICommonHud);
                  _loc3_ = _loc6_.getHudData(param2) != null;
                  break;
               case "newact":
                  _loc3_ = Boolean(_loc4_.hasActivityConfig(param2));
                  break;
               default:
                  _loc3_ = true;
            }
            return !_loc3_;
         };
         if(!dicData.isOnline())
         {
            NewDialog.showSucceedMessage("活动将在" + dicData.getOnlineDateTips() + "后开启");
            return;
         }
         sendPlace = dicData.sendPlaceA;
         if(StringUtil.isNullOrEmpty(sendPlace))
         {
            if(!StringUtil.isNullOrEmpty(notOnlineMsg))
            {
               NewDialog.showFailMessage(notOnlineMsg);
            }
            return;
         }
         this.copySendPlaceInDebugDev(sendPlace);
         arr = sendPlace.split("_");
         if(arr.length == 1)
         {
            InteractUtil.jumpScene(arr[0]);
         }
         else
         {
            if(Boolean(isNotOnline(arr[0],arr[1])))
            {
               if(!StringUtil.isNullOrEmpty(notOnlineMsg))
               {
                  NewDialog.showFailMessage(notOnlineMsg);
               }
               return;
            }
            ModalDialogManager.getInstance().clearAll();
            keys = ["arrow","hud","newact","service"];
            btnKeys = ["btnArrow","btnHud","btnNewAct","btnService"];
            arrCopy = arr.concat();
            index = keys.indexOf(arrCopy[0]);
            if(index >= 0)
            {
               arrCopy[0] = btnKeys[index];
            }
            ClickEffectHelper.doAuto(arrCopy.join("_"));
         }
      }
      
      public function jumpForPet(param1:PetDictionaryDataItem) : void
      {
         this.goToGetPet(param1,"该精灵已经绝版了喔！");
      }
      
      public function getModel() : IPcv4Model
      {
         return this._model;
      }
   }
}

