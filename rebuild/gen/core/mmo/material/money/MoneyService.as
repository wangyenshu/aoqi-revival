// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the 钻石 of 2014 are money 2 (MoneyType.DIAMOND) itself: the live service counts them as the later two kinds (25 bought, 26 given) only, so the panels said the player had none (the 2014 server's money 2 is counted too).
package mmo.material.money
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.material.money.UserMoney;
   
   public class MoneyService extends AbstractMaterialService implements IMoneyService
   {
      
      private static const QUALITY_RULES:Object = {
         "1":"D50000C100000B",
         "33":"D20000C50000B",
         "2":"A",
         "47":"B",
         "48":"A",
         "25":"A",
         "26":"A"
      };
      
      public function MoneyService()
      {
         super();
      }
      
      public function getAobi(param1:Function, param2:* = null, param3:Object = null) : *
      {
         var callback:Function = param1;
         var thisObj:* = param2;
         var params:Object = param3;
         SocketClient.instance.addEventListener("17_8",function onGetAobiNum(param1:SocketClientEvent):*
         {
            SocketClient.instance.removeEventListener("17_8",onGetAobiNum);
            if(callback != null)
            {
               callback.apply(thisObj,[param1.params.ab,params]);
            }
         });
         SocketClient.instance.sendXtMessage("UserDisplayExtension","17_8",null);
      }
      
      public function getMoneyByMoneytpye(param1:int) : int
      {
         if(param1 == MoneyType.DIAMOND)
         {
            var own:UserMoney = getMyMaterialById(MoneyType.DIAMOND) as UserMoney;
            return (own == null ? 0 : own.quantity) + this.getMoneyByMoneytpye(MoneyType.RECHARGE_DIAMOND) + this.getMoneyByMoneytpye(MoneyType.GIVEN_DIAMOND);
         }
         var _loc2_:UserMoney = getMyMaterialById(param1) as UserMoney;
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.quantity;
      }
      
      override public function init() : void
      {
         this.initMoneys();
         this.initMyMoneys();
      }
      
      public function initMoneys() : void
      {
         var _loc1_:String = "mmo.materialdata.MoneyData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this.applyQualityRules();
      }
      
      private function applyQualityRules() : void
      {
         var _loc1_:String = null;
         var _loc2_:Material = null;
         for(_loc1_ in QUALITY_RULES)
         {
            _loc2_ = this.materialsMap[_loc1_] as Material;
            if(_loc2_ != null)
            {
               _loc2_.setQualityRule(QUALITY_RULES[_loc1_] as String);
            }
         }
      }
      
      public function initMyMoneys() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserMoney = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.MONEY) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserMoney(_loc6_,_loc5_);
            this.addMyMaterial(_loc7_);
         }
         this.onInited();
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.MONEY;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMoney(_loc4_,param2);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:MoneyViewCreator = new MoneyViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:MoneyViewCreator = new MoneyViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:MoneyViewCreator = new MoneyViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

