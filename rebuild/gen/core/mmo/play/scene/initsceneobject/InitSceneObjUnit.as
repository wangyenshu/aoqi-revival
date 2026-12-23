// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.initsceneobject
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.Text;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.play.dialog.InteractUtil;
   
   public class InitSceneObjUnit
   {
      
      private var _mcSceneObj:Sprite;
      
      private var _activityName:String;
      
      private var _nameStr:String;
      
      private var _handleName:String;
      
      private var _tips:String;
      
      private var _params:String;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      public function InitSceneObjUnit(param1:String, param2:String, param3:Sprite)
      {
         super();
         this._activityName = param1;
         this._mcSceneObj = param3;
         this._nameStr = param2;
         this.initDataByNameStr();
         this.addClickListener();
      }
      
      private function initDataByNameStr() : void
      {
         var _loc1_:Array = this._nameStr.split("_");
         this._tips = _loc1_[InitSceneObjectConfig.TxtIndex_Tips];
         this._handleName = _loc1_[InitSceneObjectConfig.TxtIndex_HandleName];
         var _loc2_:Array = [];
         var _loc3_:int = InitSceneObjectConfig.TxtIndex_Params;
         while(_loc3_ < _loc1_.length)
         {
            _loc2_.push(_loc1_[_loc3_]);
            _loc3_++;
         }
         this._params = _loc2_.join("_");
         this._params = Text.getString(this._params);
      }
      
      private function addClickListener() : void
      {
         this._mcSceneObj.buttonMode = true;
         this._mcSceneObj.mouseChildren = false;
         TipsManager.getInstance().addTips(this._mcSceneObj,this._tips);
         this._mcSceneObj.addEventListener(MouseEvent.CLICK,this.onClickSceneObject);
      }
      
      private function onClickSceneObject(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         this.dealWithHandleName(this._handleName);
      }
      
      private function dealWithHandleName(param1:String) : void
      {
         switch(param1)
         {
            case InitSceneHandleTypes.TryGetService:
               InteractUtil.getService("getService_" + this._params);
               break;
            case InitSceneHandleTypes.CommonEvent:
               InteractUtil.dispatchCommonEvent(this._params);
               break;
            case InitSceneHandleTypes.ChargeActivity:
               InteractUtil.getService("getService_ChargeActivity_showMainPanelByName_" + this._params);
               break;
            case InitSceneHandleTypes.NewActivity:
               InitSceneHandleTypes.initNewAcivity(this._params);
               break;
            case InitSceneHandleTypes.GoAndAddArrow:
               this.interactHelper.addGuideArrowByKey(this._params,true);
               break;
            default:
               throw new Error("没有处理操作：" + param1);
         }
      }
      
      public function diposeSenceUnit() : void
      {
         this._mcSceneObj.removeEventListener(MouseEvent.CLICK,this.onClickSceneObject);
      }
   }
}

