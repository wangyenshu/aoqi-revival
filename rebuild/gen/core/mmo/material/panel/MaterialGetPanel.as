// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AddMaterialFailData;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialGetPanel;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.ResultConst;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.nicknamecard.INickNameCard;
   import mmo.interfaces.petflaunt.IPetflauntService;
   import mmo.material.panel.specialcommondata.LegendStoneCommonData;
   import mmo.material.panel.specialcommondata.StarGodCommonData;
   import mmo.material.panel.specialcommondata.SummaryCommonData;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class MaterialGetPanel extends EventDispatcher implements IMaterialGetPanel
   {
      
      private static const USE_UNIFIED_SUMMARY_PANEL:Boolean = true;
      
      private var queue:Array;
      
      private var isProcessing:Boolean = false;
      
      private var currentData:MaterialPanelData;
      
      public function MaterialGetPanel()
      {
         super();
         this.queue = [];
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         if(this.queue.length > 0)
         {
            this.processQueue();
         }
      }
      
      public function showPanel(param1:int, param2:int, param3:int, param4:Function = null) : void
      {
         if(param3 <= 0)
         {
            return;
         }
         var _loc5_:MaterialPanelData = MaterialPanelData.createPanelData(param4,new MaterialCommonData(param1,param2,param3));
         this.queue.push(_loc5_);
         this.processQueue();
      }
      
      public function showTips(param1:int, param2:int, param3:int, param4:Function = null) : void
      {
         if(param3 <= 0)
         {
            return;
         }
         var _loc5_:MaterialPanelData = MaterialPanelData.createTipsData(param4,param1,param2,param3);
         this.queue.push(_loc5_);
         this.processQueue();
      }
      
      public function showPanelWithChangeSet(param1:int, param2:Function = null, param3:Boolean = true, param4:Boolean = true) : void
      {
         var fun:Function = null;
         var changeSetId:int = param1;
         var callBack:Function = param2;
         var isShowFailMsg:Boolean = param3;
         var isShowPetflaunt:Boolean = param4;
         var amountUpdate:IAmountUpdateService = ServiceContainer.getService(IAmountUpdateService);
         var materialArr:Array = amountUpdate.getServerMaterialValue(changeSetId);
         if(isShowFailMsg)
         {
            fun = function():void
            {
               showFailMsg(changeSetId,callBack);
            };
            this.showPanelWithArray(materialArr,fun,isShowPetflaunt);
         }
         else
         {
            this.showPanelWithArray(materialArr,callBack,isShowPetflaunt);
         }
      }
      
      public function showPanelWithArray(param1:Array, param2:Function = null, param3:Boolean = true) : void
      {
         var _loc6_:MaterialPanelData = null;
         if(param1 == null || param1.length == 0)
         {
            if(param2 != null)
            {
               param2.apply();
            }
            return;
         }
         var _loc4_:Array = this.getSummaryData(param1,param3);
         if(_loc4_ == null || _loc4_.length == 0)
         {
            if(param2 != null)
            {
               param2.apply();
            }
            return;
         }
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = MaterialPanelData.createPanelData(_loc5_ == _loc4_.length - 1 ? param2 : null,_loc4_[_loc5_]);
            this.queue.push(_loc6_);
            _loc5_++;
         }
         this.processQueue();
      }
      
      public function showFailMsg(param1:int, param2:Function = null) : void
      {
         var arrayAddToMailMsgs:Array = null;
         var changeSetId:int = param1;
         var callBack:Function = param2;
         var au:IAmountUpdateService = ServiceContainer.getService(IAmountUpdateService) as IAmountUpdateService;
         var arr:Array = changeSetId == 0 ? null : au.getAddMaterialFailDatas(changeSetId);
         arrayAddToMailMsgs = au.getAddMaterialFailToMailDatas(changeSetId);
         this.showFailMsgWithArray(arr,function():*
         {
            showAddMaterialToMailTips(arrayAddToMailMsgs,callBack);
         });
      }
      
      private function showAddMaterialToMailTips(param1:Array, param2:Function = null) : void
      {
         var strMsg:String;
         var arrayAddToMailMsgs:Array = param1;
         var callBack:Function = param2;
         if(arrayAddToMailMsgs == null || arrayAddToMailMsgs.length == 0)
         {
            ActUtil.applyCallback(callBack);
            return;
         }
         strMsg = arrayAddToMailMsgs.shift();
         NewDialogWithCallback.showSucceedMessage(strMsg,function():*
         {
            showAddMaterialToMailTips(arrayAddToMailMsgs,callBack);
         });
      }
      
      public function showFailMsgWithArray(param1:Array, param2:Function = null) : void
      {
         var _loc7_:ResultConst = null;
         var _loc8_:int = 0;
         var _loc9_:Array = null;
         var _loc10_:AddMaterialFailData = null;
         var _loc11_:* = undefined;
         var _loc12_:AddMaterialFailData = null;
         var _loc13_:IMaterialService = null;
         if(param1 == null || param1.length == 0)
         {
            if(param2 != null)
            {
               param2.apply();
            }
            return;
         }
         var _loc3_:String = "主人，";
         var _loc4_:String = _loc3_;
         var _loc5_:Boolean = false;
         var _loc6_:Array = [];
         for each(_loc7_ in ResultConst.resultMap)
         {
            _loc9_ = [];
            for each(_loc10_ in param1)
            {
               if(_loc10_.resultCode == _loc7_.resultId)
               {
                  if(_loc7_.resultId == ResultConst.NICKNAME_CARD_EXCEED_MAX_QUANTITY.resultId)
                  {
                     this.showDeleteNickNameCardPanel();
                  }
                  else
                  {
                     _loc9_.push(_loc10_);
                  }
               }
            }
            _loc11_ = 0;
            while(_loc11_ < _loc9_.length)
            {
               _loc12_ = _loc9_[_loc11_];
               _loc13_ = ServiceContainer.getMaterialService(_loc12_.materialTpyeIdData.type);
               _loc9_[_loc11_] = "<font color=\'#FF6600\'>" + _loc13_.getMaterialById(_loc12_.materialTpyeIdData.id).name + "</font>";
               _loc11_++;
            }
            if(_loc9_.length > 0)
            {
               _loc4_ += "你的" + _loc9_.join("、") + _loc7_.desc + "。";
            }
            if(_loc4_ != _loc3_)
            {
               _loc6_.push(_loc4_);
               _loc4_ = _loc3_;
            }
         }
         _loc8_ = 0;
         while(_loc8_ < _loc6_.length)
         {
            NewDialogWithCallback.showFailMessage(_loc6_[_loc8_],_loc8_ == _loc6_.length - 1 ? param2 : null);
            _loc5_ = true;
            _loc8_++;
         }
         if(!_loc5_)
         {
            InteractUtil.applyCallback(param2);
         }
      }
      
      private function onClose(param1:Boolean = true) : void
      {
         this.isProcessing = false;
         if(!param1)
         {
            return;
         }
         if(this.currentData.funcBack != null)
         {
            (this.currentData.funcBack as Function).apply(null);
         }
         this.processQueue();
      }
      
      private function processQueue() : void
      {
         var _loc1_:IPetflauntService = null;
         if(this.isProcessing)
         {
            return;
         }
         if(this.queue.length <= 0)
         {
            CommonEventDispatcher.instance.dispatchEvent(new Event("OnShowAllMaterialGetTips"));
            return;
         }
         this.isProcessing = true;
         this.currentData = this.queue.shift();
         if(this.currentData.panelType == MaterialPanelData.TYPE_SUMMARY)
         {
            if(USE_UNIFIED_SUMMARY_PANEL)
            {
               new UnifiedSummaryGetPanel().showPanel(this.currentData,this.onClose);
            }
            else
            {
               new SummaryGetPanel().showPanel(this.currentData,this.onClose);
            }
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_MONEY_NOAUTOSCALE)
         {
            new MoneyPanel_NoAutoScale().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_TIPS)
         {
            new ItemGetTips().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_PANEL)
         {
            if(ServiceContainer.getMaterialService(this.currentData.commonData.type) == null)
            {
               this.onClose(true);
               return;
            }
            new ItemGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_PET_EGG)
         {
            new PetEggGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_PET)
         {
            _loc1_ = ServiceContainer.getService(IPetflauntService);
            _loc1_.showDefaultPanel(this.currentData.commonData.id,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FAMILY)
         {
            new MoneyPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_MASTER)
         {
            new MoneyPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FURNITURE)
         {
            new FurniturePanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FARM)
         {
            new FarmGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_STARGOD)
         {
            new StarGodGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FLOWER)
         {
            new FlowerGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_BUDDOMAIN)
         {
            new BudDomainItemGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.GOLDEN_FIGHT_TEAM_SCORE)
         {
            new MoneyPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_GUARD_STONE)
         {
            new GuardStoneGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FOSSIL || this.currentData.panelType == MaterialPanelData.TYPE_ANTIQUE)
         {
            new FossilItemGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_FAIRY)
         {
            new FairyGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_NICKNAMECARD)
         {
            new NickNameCardGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.panelType == MaterialPanelData.TYPE_NOBLE_SCORE)
         {
            new MoneyPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.commonData.type == MaterialTypes.MONEY)
         {
            new MoneyPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.commonData.type == MaterialTypes.HOMELAND_ITEM)
         {
            new HomelandGetPanel().showPanel(this.currentData,this.onClose);
         }
         else if(this.currentData.commonData.type == MaterialTypes.E4P_AWAKEN_ITEM || this.currentData.commonData.type == MaterialTypes.EQUIPMENT4PET_ITEM)
         {
            new EquipmentGetPanel().showPanel(this.currentData,this.onClose);
         }
         else
         {
            this.onClose(true);
         }
      }
      
      private function showDeleteNickNameCardPanel() : void
      {
         ServiceContainer.tryGetService(INickNameCard,function(param1:INickNameCard, param2:Object):void
         {
            param1.showDeleteCardPanel();
         });
      }
      
      private function getSummaryData(param1:Array, param2:Boolean = true) : Array
      {
         var _loc9_:MaterialCommonData = null;
         var _loc12_:int = 0;
         var _loc13_:IMaterialFactory = null;
         var _loc14_:IMaterialService = null;
         var _loc15_:Material = null;
         this.summaryMaterial(param1);
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         var _loc6_:Array = [];
         var _loc7_:Array = [];
         var _loc8_:Array = [];
         var _loc10_:int = 0;
         for(; _loc10_ < param1.length; _loc10_++)
         {
            _loc9_ = MaterialCommonData(param1[_loc10_]);
            if(!(_loc9_ == null || _loc9_.type == 119 || _loc9_.num <= 0 && _loc9_.type != MaterialTypes.EQUIPMENT4PET_ITEM && _loc9_.type != MaterialTypes.EQUIPMENT4PET_ITEM))
            {
               if(_loc9_.type == MaterialTypes.HOMELAND_ITEM)
               {
                  _loc12_ = _loc9_.id * 10000 + _loc9_.num;
                  _loc13_ = ServiceContainer.getService(IMaterialFactory) as IMaterialFactory;
                  _loc14_ = _loc13_.getService(_loc9_.type);
                  _loc15_ = _loc14_.getMaterialById(_loc12_);
                  if(_loc15_ == null)
                  {
                     continue;
                  }
               }
               if(_loc9_.type == MaterialTypes.MONEY)
               {
                  if(_loc9_.id == MoneyType.DIAMOND || _loc9_.id == MoneyType.RECHARGE_DIAMOND || _loc9_.id == MoneyType.GIVEN_DIAMOND)
                  {
                     _loc3_.push(_loc9_);
                  }
                  else if(_loc9_.id == MoneyType.NORMAL_JIN_BI)
                  {
                     _loc4_.push(_loc9_);
                  }
                  else if(_loc9_.id == MoneyType.GOLD_BEAN)
                  {
                     _loc5_.push(_loc9_);
                  }
                  else
                  {
                     _loc8_.push(_loc9_);
                  }
               }
               else if(param2 && _loc9_.type == MaterialTypes.TYPE_PET)
               {
                  _loc6_.push(_loc9_);
               }
               else if(_loc9_.type == MaterialTypes.HERO_FAIRY)
               {
                  _loc7_.push(_loc9_);
               }
               else
               {
                  _loc8_.push(_loc9_);
               }
            }
         }
         var _loc11_:Array = _loc6_.slice();
         _loc8_ = _loc3_.concat(_loc4_).concat(_loc5_).concat(_loc8_);
         if(_loc8_.length > 0)
         {
            _loc11_.push(new SummaryCommonData(_loc8_));
         }
         return _loc11_.concat(_loc7_);
      }
      
      private function summaryMaterial(param1:Array) : void
      {
         var key:String = null;
         var num:int = 0;
         var commonData:MaterialCommonData = null;
         var materialArr:Array = param1;
         var materialMap:Object = {};
         var i:int = materialArr.length - 1;
         while(i >= 0)
         {
            commonData = materialArr[i];
            if(!(commonData.type == MaterialTypes.EQUIPMENT4PET_ITEM || commonData.type == MaterialTypes.TYPE_PET || commonData.type == MaterialTypes.RIDE_PET_CARD))
            {
               if(commonData.type == MaterialTypes.TYPE_STARGOD || commonData.type == MaterialTypes.LEGEND_STONE)
               {
                  key = commonData.type + ":" + commonData.id + ":" + commonData.reserve1;
                  num = 1;
               }
               else
               {
                  key = commonData.type + ":" + commonData.id;
                  num = int(commonData.num);
               }
               if(materialMap.hasOwnProperty(key))
               {
                  materialMap[key] += num;
               }
               else
               {
                  materialMap[key] = num;
               }
               materialArr.splice(i,1);
            }
            i--;
         }
         for(key in materialMap)
         {
            switch(parseInt(key.split(":")[0]))
            {
               case MaterialTypes.TYPE_STARGOD:
                  materialArr.push(new StarGodCommonData(key + ":" + materialMap[key]));
                  break;
               case MaterialTypes.LEGEND_STONE:
                  materialArr.push(new LegendStoneCommonData(key + ":" + materialMap[key]));
                  break;
               default:
                  materialArr.push(new MaterialCommonData(key + ":" + materialMap[key]));
            }
         }
         materialArr.sort(function(param1:MaterialCommonData, param2:MaterialCommonData):int
         {
            return param1.type - param2.type;
         });
      }
   }
}

