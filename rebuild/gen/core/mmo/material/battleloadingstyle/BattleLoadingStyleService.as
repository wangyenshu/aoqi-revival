// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battleloadingstyle
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.GlobalVariable;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.battleloadingstyle.BattleLoadingStyle;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class BattleLoadingStyleService extends AbstractMaterialService implements IBattleLoadingStyleService
   {
      
      private static const DEFAULT_STYLE:int = 1;
      
      private static const CHOSEN_LIMIT:int = 3;
      
      private static const DATA:Object = {
         "1":new BattleLoadingStyle(1,"最初的战斗","",1,"",""),
         "2":new BattleLoadingStyle(2,"爆裂对决","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于2022年长假金卡功能获得，可在战前准备界面更换使用~","A"),
         "3":new BattleLoadingStyle(3,"决战云顶","btnNewAct_fourgiftofpet_showMainPanel",0,"全新战前加载海报，于一键4重礼 新春购无忧获得，可在战前准备界面更换使用~","A"),
         "4":new BattleLoadingStyle(4,"璨金之巅","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "5":new BattleLoadingStyle(5,"冰淇淋酷浪","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "6":new BattleLoadingStyle(6,"清风明月","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "7":new BattleLoadingStyle(7,"新春热斗","btnNewAct_fourgiftofpet_showMainPanel_1",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "8":new BattleLoadingStyle(8,"星海无垠","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "9":new BattleLoadingStyle(9,"VIP12周年庆","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "10":new BattleLoadingStyle(10,"风暴裂隙","btnNewAct_holidaygoldencard_showMainPanel",0,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A"),
         "11":new BattleLoadingStyle(11,"鹤舞仙踪","btnNewAct_storeexchangeframework_showMainPanel_1",1,"全新战前加载海报，于永恒战场商店获得，可在战前准备界面更换使用~","A"),
         "12":new BattleLoadingStyle(12,"13周年庆","btnNewAct_storeexchangeframework_showMainPanel_1",1,"全新战前加载海报，于永恒战场商店获得，可在战前准备界面更换使用~","A"),
         "13":new BattleLoadingStyle(13,"悠然度假","btnNewAct_storeexchangeframework_showMainPanel_1",1,"全新战前加载海报，于永恒战场商店获得，可在战前准备界面更换使用~","A"),
         "14":new BattleLoadingStyle(14,"14周年庆","btnNewAct_storeexchangeframework_showMainPanel_2",1,"全新战前加载海报，于奥奇之星商店获得，可在战前准备界面更换使用~","A"),
         "15":new BattleLoadingStyle(15,"神铸之刻","btnNewAct_holidaygoldencard2026_showMainPanel",1,"全新战前加载海报，于花钻积分抽豪礼获得，可在战前准备界面更换使用~","A")
      };
      
      private static const CHOSEN_UPDATED:String = "battleloadingstyle_chosen_update";
      
      private static const PREFERENCE_UPDATED:String = "battleloadingstyle_preference_update";
      
      private var _displayPreference:int;
      
      private var _chosenStyleIds:Array = [];
      
      public function BattleLoadingStyleService()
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
      
      private function onLoadData(param1:SocketClientEvent) : void
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         SocketClient.instance.removeEventListener("3_1_1",this.onLoadData);
         this._chosenStyleIds = [];
         var _loc2_:Array = param1.params["cbi"];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_]["type"] == 5)
            {
               this._displayPreference = _loc2_[_loc3_]["ism"];
               _loc4_ = _loc2_[_loc3_]["ids"];
               _loc5_ = 0;
               while(_loc5_ < _loc4_.length)
               {
                  this.pushChosen(_loc4_[_loc5_]);
                  _loc5_++;
               }
               break;
            }
            _loc3_++;
         }
         this._chosenStyleIds.length == 0 && this._chosenStyleIds.push(DEFAULT_STYLE);
         onInited();
      }
      
      private function pushChosen(param1:int) : void
      {
         if(param1 > 0 && this._chosenStyleIds.indexOf(param1) == -1)
         {
            this._chosenStyleIds.push(param1);
         }
      }
      
      private function initUse() : void
      {
         if(GlobalVariable.instance.getVar("3_1_1") == null)
         {
            SocketClient.instance.addEventListener("3_1_1",this.onLoadData);
         }
         else
         {
            this.onLoadData(GlobalVariable.instance.getVar("3_1_1") as SocketClientEvent);
         }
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
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.BATTLE_LOADING_STYLE) as Array;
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
         return MaterialTypes.BATTLE_LOADING_STYLE;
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
      
      public function getAllStyle() : Array
      {
         var _loc2_:BattleLoadingStyle = null;
         var _loc1_:Array = [];
         for each(_loc2_ in DATA)
         {
            _loc1_.push(_loc2_);
         }
         return _loc1_;
      }
      
      public function getStyle(param1:int) : BattleLoadingStyle
      {
         return DATA[param1.toString()];
      }
      
      public function showPanel() : void
      {
      }
      
      public function showInContainer(param1:Sprite) : void
      {
         new BattleLoadingStyleGalleryPanel(param1).show();
      }
      
      public function loadStyleRes(param1:Array, param2:Function, param3:ApplicationDomain) : void
      {
         var url:String;
         var cls:String;
         var view:DisplayObject;
         var onGetViewRes:Function = null;
         var styleIds:Array = param1;
         var callback:Function = param2;
         var domain:ApplicationDomain = param3;
         onGetViewRes = function(param1:DisplayObject):void
         {
            if(callback != null)
            {
               callback.apply(null,[param1]);
            }
         };
         var id:int = this.getUseStyle(styleIds);
         domain == null && (domain = ApplicationDomainGetter.getTempDomain());
         url = "battleloadingstyle/style_" + id;
         cls = "mmo.battleloadingstyle.LoadingStyle_" + id;
         view = InstanceUtil.getInstance(cls,domain);
         if(view != null)
         {
            onGetViewRes(view);
         }
         else
         {
            ResScheduler.getResource(url,onGetViewRes,cls,null,null,ResPriority.NORMAL,false,domain);
         }
      }
      
      private function getUseStyle(param1:Array) : int
      {
         var styleIds:Array = param1;
         styleIds = styleIds.filter(function(param1:int, ... rest):Boolean
         {
            return param1 != DEFAULT_STYLE;
         });
         return styleIds.length > 0 ? int(styleIds[0]) : DEFAULT_STYLE;
      }
      
      public function getDisplayPreference() : int
      {
         return this._displayPreference;
      }
      
      public function setChooseStyle(param1:int) : void
      {
         var _loc2_:Array = this._chosenStyleIds.concat();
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
         this.setUse(_loc2_);
      }
      
      private function setUse(param1:Array) : void
      {
         var onRes:Function = null;
         var setIds:Array = param1;
         onRes = function(param1:SocketClientEvent):void
         {
            var _loc2_:String = null;
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_5",onRes);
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
            _chosenStyleIds = setIds.length > 0 ? setIds : [DEFAULT_STYLE];
            CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(CHOSEN_UPDATED,{}));
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_5",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_5",{"ids":setIds});
      }
      
      public function isStyleChosen(param1:int) : Boolean
      {
         return this._chosenStyleIds.indexOf(param1) != -1;
      }
      
      public function setDisplayPreference(param1:int) : void
      {
         var onRes:Function = null;
         var value:int = param1;
         onRes = function(param1:SocketClientEvent):void
         {
            var _loc2_:String = null;
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_5",onRes);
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
            _displayPreference = value;
            CommonEventDispatcher.instance.dispatchEvent(new CommonEvent(PREFERENCE_UPDATED,{"value":_displayPreference}));
         };
         ProgressFullSprite.show();
         SocketClient.instance.addEventListener("3_1_5",onRes);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_5",{"ism":Boolean(value)});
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
         var viewCreator:BattleLoadingStyleCreator = new BattleLoadingStyleCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:BattleLoadingStyleCreator = new BattleLoadingStyleCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:BattleLoadingStyleCreator = new BattleLoadingStyleCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

