// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebackground
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.GlobalVariable;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.battlebackground.BattleBackground;
   import mmo.interfaces.material.battlebackground.IBattleBackgroundService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.play.dialog.InteractUtil;
   
   public class BattleBackgroundService extends AbstractMaterialService implements IBattleBackgroundService
   {
      
      private static const DEFAULT_BG:int = 1;
      
      private static const CHOSEN_LIMIT:int = 3;
      
      private static const DATA:Object = {
         "1":new BattleBackground(1,"默认战斗背景","","","",1,"","A"),
         "2":new BattleBackground(2,"次元战斗背景","","5503","",1,"","A"),
         "3":new BattleBackground(3,"超神战斗背景","","5623","",1,"","A"),
         "4":new BattleBackground(4,"无烬战斗背景","","5780","",1,"","A"),
         "5":new BattleBackground(5,"王者战斗背景","","5238","",1,"","A"),
         "6":new BattleBackground(6,"秩序战斗背景","","6025","",1,"","A"),
         "7":new BattleBackground(7,"双生白天战斗背景","","5733#5732","",1,"","A"),
         "8":new BattleBackground(8,"双生黑夜战斗背景","","5733#5732","",1,"","A"),
         "9":new BattleBackground(9,"希望战斗背景","","5847","",1,"","A"),
         "10":new BattleBackground(10,"路因加德战斗背景","","4995","",1,"","A"),
         "11":new BattleBackground(11,"薄伽丘战斗背景","","5676","",1,"","A"),
         "12":new BattleBackground(12,"不休战斗背景","","5262","",1,"","A"),
         "13":new BattleBackground(13,"奈非利塔战斗背景","","5990","",1,"","A"),
         "14":new BattleBackground(14,"秩序冠军白天战斗背景","","","131",1,"","A"),
         "15":new BattleBackground(15,"秩序冠军黑夜战斗背景","","","132",1,"","A"),
         "16":new BattleBackground(16,"秩序冠军黄昏战斗背景","","","136",1,"","A"),
         "17":new BattleBackground(17,"路因冠军战斗背景","","","274",1,"","A"),
         "18":new BattleBackground(18,"希望冠军战斗背景","","","359",1,"","A"),
         "19":new BattleBackground(19,"薄伽丘冠军战斗背景","","","476",1,"","A"),
         "20":new BattleBackground(20,"沙滩战斗背景","","","215#217#206#209#204#214",1,"","A"),
         "21":new BattleBackground(21,"星尘战场战斗背景","","","",1,"","A"),
         "22":new BattleBackground(22,"无烬冠军战斗背景","","","578",1,"","A"),
         "23":new BattleBackground(23,"次元冠军战斗背景","","","581",1,"","A"),
         "24":new BattleBackground(24,"雷战斗背景","","6984","",1,"","A"),
         "25":new BattleBackground(25,"奈非利塔冠军战斗背景","","","669",1,"","A"),
         "26":new BattleBackground(26,"不休冠军战斗背景","","","690",1,"","A"),
         "27":new BattleBackground(27,"果宝特攻战斗背景","btnNewAct_guobaocenter_showMainPanel_2","","",1,"","A")
      };
      
      private static const CHOSEN_UPDATED:String = "battlebackground_chosen_update";
      
      private static const PREFERENCE_UPDATED:String = "battlebackground_preference_update";
      
      private var _displayPreference:int;
      
      private var _chosenBgIds:Array = [];
      
      public function BattleBackgroundService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
         this.initUse();
         this._displayPreference = 0;
         onInited();
      }
      
      private function initItems() : void
      {
         this.materialsMap = DATA;
      }
      
      private function initUse() : void
      {
         if(GlobalVariable.instance.getVar("3_8_0") == null)
         {
            SocketClient.instance.addEventListener("3_8_0",this.onLoadData);
            SocketClient.instance.sendXtMessage("MaterialExtension","3_8_0",null);
            this._chosenBgIds = [DEFAULT_BG];
         }
         else
         {
            this.onLoadData(GlobalVariable.instance.getVar("3_8_0") as SocketClientEvent);
         }
      }
      
      private function pushChosen(param1:int) : void
      {
         if(param1 > 0 && this._chosenBgIds.indexOf(param1) == -1)
         {
            this._chosenBgIds.push(param1);
         }
      }
      
      private function onLoadData(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener("3_8_0",this.onLoadData);
         this._chosenBgIds = [];
         var _loc2_:Array = param1.params["ids"];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            this.pushChosen(_loc2_[_loc3_]);
            _loc3_++;
         }
         this._chosenBgIds.length == 0 && this._chosenBgIds.push(DEFAULT_BG);
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserMaterial = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.BATTLE_BACKGROUND) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserMaterial(_loc7_,this.materialType,_loc5_,_loc6_);
            this.addMyMaterial(_loc8_);
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.BATTLE_BACKGROUND;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      public function getDisplayPreference() : int
      {
         return this._displayPreference;
      }
      
      public function setDisplayPreference(param1:int) : void
      {
         this.setUse(this._chosenBgIds,param1);
      }
      
      public function goGet(param1:int) : void
      {
         var arr:Array = null;
         var commonHud:ICommonHud = null;
         var newAct:INewActivityService = null;
         var params:Object = null;
         var serviceName:String = null;
         var functionName:String = null;
         var id:int = param1;
         var bg:BattleBackground = getMaterialById(id) as BattleBackground;
         var petIds:* = bg.petIds;
         var group:* = bg.groupIds;
         if(petIds.length > 0 || group.length > 0)
         {
            new BattleBackgroundPetListPanel(bg).show();
            return;
         }
         if(StringUtil.isNullOrEmpty(bg.linkObtain))
         {
            NewDialog.showFailMessage("已绝版");
            return;
         }
         ModalDialogManager.getInstance().clearAll();
         arr = bg.linkObtain.split("_");
         if(arr.length == 1)
         {
            InteractUtil.jumpScene(arr[0]);
         }
         else
         {
            switch(arr[0])
            {
               case "arrow":
                  InteractUtil.addGuideArrowByKey(arr[1]);
                  break;
               case "hud":
                  commonHud = ServiceContainer.getService(ICommonHud);
                  commonHud.showHudPanel(arr[1]);
                  break;
               case "newact":
               case "btnNewAct":
                  newAct = ServiceContainer.getService(INewActivityService);
                  params = arr.length > 2 ? arr[2] : null;
                  newAct.loadAndInitNormalActivity(arr[1],params);
                  break;
               case "service":
                  arr.shift();
                  serviceName = arr.shift();
                  functionName = arr.shift();
                  ProgressFullSprite.show();
                  ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     var _loc3_:Function = param1[functionName] as Function;
                     _loc3_.apply(null,arr);
                  });
            }
         }
      }
      
      public function setChooseGround(param1:int) : void
      {
         var _loc2_:Array = this._chosenBgIds.concat();
         if(_loc2_.indexOf(param1) != -1)
         {
            _loc2_.splice(_loc2_.indexOf(param1),1);
         }
         else
         {
            if(_loc2_.length >= CHOSEN_LIMIT)
            {
               _loc2_.shift();
            }
            _loc2_.push(param1);
         }
         this.setUse(_loc2_,this._displayPreference);
      }
      
      private function setUse(param1:Array, param2:int) : void
      {
         var onRes:Function = null;
         var setIds:Array = param1;
         var ismy:int = param2;
         onRes = function(param1:SocketClientEvent):void
         {
            var _loc2_:String = null;
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_7",onRes);
            if(param1.params.r != 1)
            {
               _loc2_ = "设置失败:" + param1.params.r;
               NewDialog.showFailMessage(_loc2_);
            }
            else
            {
               after();
            }
         };
         var after:Function = function():void
         {
            _chosenBgIds = setIds.length > 0 ? setIds : [DEFAULT_BG];
            var _loc1_:* = _displayPreference == ismy ? CHOSEN_UPDATED : PREFERENCE_UPDATED;
            _displayPreference = ismy;
            CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(_loc1_,{}));
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_7",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_7",{
            "ids":setIds,
            "ism":Boolean(ismy)
         });
      }
      
      public function isBgChoose(param1:int) : Boolean
      {
         return this._chosenBgIds.indexOf(param1) != -1;
      }
      
      public function get chosenBgIds() : Array
      {
         return this._chosenBgIds.concat();
      }
      
      public function getUseBackground() : String
      {
         var arr:* = this._chosenBgIds.filter(function(param1:int, ... rest):Boolean
         {
            return param1 != DEFAULT_BG;
         });
         var id:* = arr.length > 0 ? arr[0] : DEFAULT_BG;
         var scene:* = DATA[id].url;
         return scene;
      }
      
      public function hasBackgroundData(param1:String) : Boolean
      {
         return DATA[param1];
      }
      
      public function showInContainer(param1:Sprite) : void
      {
         new BattleBackgroundPanel(param1).show();
      }
      
      public function getAllBackground() : Array
      {
         var _loc2_:* = undefined;
         var _loc1_:Array = [];
         for each(_loc2_ in DATA)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function hasObtained(param1:int) : Boolean
      {
         if(param1 == DEFAULT_BG)
         {
            return true;
         }
         return Boolean(this.getMyMaterialById(param1)) && this.getMyMaterialById(param1).quantity > 0;
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):void
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:BattleBackgroundCreator = new BattleBackgroundCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:BattleBackgroundCreator = new BattleBackgroundCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:BattleBackgroundCreator = new BattleBackgroundCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

