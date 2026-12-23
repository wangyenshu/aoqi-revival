// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.xpanel
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   
   public class XDialog extends XPanel
   {
      
      protected static const CT_NONE:int = 0;
      
      protected static const CT_DIAMOND:int = 1;
      
      protected static const CT_GOLD:int = 2;
      
      protected static const CT_EXTENSION:int = 1879048192;
      
      private static var sDialogStackMap:Dictionary = new Dictionary();
      
      public var confirmFunc:Function = null;
      
      public var closeCallback:Function = null;
      
      public var showCallback:Function = null;
      
      private var _consumeType:int = 0;
      
      private var _myMoney:int;
      
      private var _needMoney:int;
      
      protected var _content:MovieClip;
      
      protected var _paramsIn:Object;
      
      protected var _paramsOut:Object;
      
      private var _stackName:String;
      
      public function XDialog(param1:String, param2:String, param3:Object = null, param4:String = null, param5:uint = 0)
      {
         super(param1,param2,param5);
         this._paramsIn = param3;
         this._stackName = param4;
      }
      
      private static function pushToStack(param1:XDialog) : void
      {
         var _loc2_:String = param1._stackName;
         if(_loc2_ == null)
         {
            _loc2_ = getQualifiedClassName(param1);
         }
         var _loc3_:Vector.<XDialog> = sDialogStackMap[_loc2_];
         if(_loc3_ == null)
         {
            sDialogStackMap[_loc2_] = _loc3_ = new Vector.<XDialog>();
         }
         _loc3_.push(param1);
      }
      
      private static function removeFromStack(param1:XDialog) : void
      {
         var _loc2_:String = param1._stackName;
         if(_loc2_ == null)
         {
            _loc2_ = getQualifiedClassName(param1);
         }
         var _loc3_:Vector.<XDialog> = sDialogStackMap[_loc2_];
         if(_loc3_ == null)
         {
            return;
         }
         var _loc4_:int = _loc3_.indexOf(param1);
         if(_loc4_ != -1)
         {
            _loc3_.splice(_loc4_,1);
         }
         if(_loc3_.length == 0)
         {
            delete sDialogStackMap[_loc2_];
         }
      }
      
      protected static function closeCascade(param1:Object, param2:Boolean = true) : void
      {
         var _loc3_:String = null;
         var _loc5_:XDialog = null;
         if(param1 is Class)
         {
            _loc3_ = getQualifiedClassName(param1);
         }
         else
         {
            if(!(param1 is XDialog))
            {
               throw new Error("Invalid tag: " + param1);
            }
            _loc3_ = (param1 as XDialog)._stackName;
            if(_loc3_ == null)
            {
               _loc3_ = getQualifiedClassName(param1);
            }
         }
         var _loc4_:Vector.<XDialog> = sDialogStackMap[_loc3_];
         if(_loc4_ == null)
         {
            return;
         }
         while(_loc4_.length > 0)
         {
            _loc5_ = _loc4_.pop();
            if(param2)
            {
               _loc5_.closeCallback = null;
            }
            _loc5_.close();
         }
         delete sDialogStackMap[_loc3_];
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnConfirm",this.onClickConfirm);
         _clickHelper.regRegexFunc("btnConfirm_[0-9]+",this.onClickConfirmMulti);
      }
      
      final override protected function initComponent(param1:MovieClip) : void
      {
         var res:MovieClip = param1;
         super.initComponent(res);
         if((this._content = res["content"]) == null)
         {
            this._content = res;
         }
         try
         {
            this.initSpec(this._content);
         }
         catch(e:Error)
         {
            initError(e);
            throw e;
         }
      }
      
      override public function applyShowPanelEndFunc() : void
      {
         super.applyShowPanelEndFunc();
         pushToStack(this);
         if(this.showCallback != null)
         {
            this.showCallback();
         }
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         if(this.closeCallback != null)
         {
            switch(this.closeCallback.length)
            {
               case 0:
                  this.closeCallback();
                  break;
               case 1:
                  this.closeCallback(this.getParamsOut());
                  break;
               case 2:
                  this.closeCallback(null,this.getParamsOut());
                  break;
               default:
                  throw new Error("closeCallback params length is invalid.");
            }
         }
         removeFromStack(this);
      }
      
      final override protected function getSpecRoot() : MovieClip
      {
         return this._content;
      }
      
      protected function initSpec(param1:MovieClip) : void
      {
      }
      
      protected function initError(param1:Error) : void
      {
      }
      
      protected function getParamsOut() : Object
      {
         return this._paramsOut;
      }
      
      final protected function putParamsOut(param1:String, param2:Object) : void
      {
         if(this._paramsOut == null)
         {
            this._paramsOut = new Object();
         }
         this._paramsOut[param1] = param2;
      }
      
      final protected function enableConsume(param1:int, param2:int) : void
      {
         switch(this._consumeType = param1)
         {
            case CT_NONE:
               return;
            case CT_DIAMOND:
            case CT_GOLD:
            case CT_EXTENSION:
               break;
            default:
               throw new Error("非法的 consumeType 值：" + param1);
         }
         this.setNeedMoney(this._needMoney = param2);
         this.refreshMyMoney();
      }
      
      final protected function enableConsumeX(param1:int, param2:Array, param3:int = 1) : void
      {
         var _loc4_:Object = null;
         if(param1 < param2.length)
         {
            _loc4_ = param2[param1];
         }
         else
         {
            _loc4_ = param2[param2.length - 1];
         }
         setFrame(_loc4_ is String ? 1 : 2,"mcCenter");
         this.enableConsume(_loc4_ is int ? CT_DIAMOND : CT_GOLD,int(_loc4_) * param3);
      }
      
      private function onClickConfirm() : void
      {
         if(this._consumeType == CT_NONE || this._needMoney <= this._myMoney)
         {
            if(this.confirmFunc == null)
            {
               throw new Error("You click \"btnConfirm\", but confirmFunc is null");
            }
            switch(this.confirmFunc.length)
            {
               case 0:
                  this.confirmFunc();
                  break;
               case 1:
                  this.confirmFunc(this);
                  break;
               case 2:
                  this.confirmFunc(this,this.getParamsOut());
                  break;
               default:
                  throw new Error("confirmFunc params length is invalid.");
            }
         }
         else
         {
            this.showNotEnoughMoneyDialog();
         }
      }
      
      private function onClickConfirmMulti(param1:String) : void
      {
         this.putParamsOut("confirmIndex",int(param1.split("_")[1]));
         this.onClickConfirm();
      }
      
      private function showNotEnoughMoneyDialog() : void
      {
         if(this._consumeType == CT_DIAMOND)
         {
            NewDialogWithCallback.showNotEnoughDiamondDialog(this.refreshMyMoney,this._needMoney);
         }
         else if(this._consumeType == CT_GOLD)
         {
            NewDialogWithCallback.showNotEnoughGoldDialog(this.refreshMyMoney);
         }
         else if(this._consumeType == CT_EXTENSION)
         {
            this.showNotEnoughMoneyDialogExt(this.refreshMyMoney,this._needMoney);
         }
      }
      
      protected function showNotEnoughMoneyDialogExt(param1:Function, param2:int) : void
      {
      }
      
      private function refreshMyMoney() : void
      {
         var _loc2_:int = 0;
         if(this._consumeType == CT_EXTENSION)
         {
            this.setMyMoney(this._myMoney = this.getMyMoneyExt());
            return;
         }
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService);
         if(this._consumeType == CT_DIAMOND)
         {
            _loc2_ = int(MoneyType.DIAMOND);
         }
         else if(this._consumeType == CT_GOLD)
         {
            _loc2_ = int(MoneyType.NORMAL_JIN_BI);
         }
         this.setMyMoney(this._myMoney = _loc1_.getMoneyByMoneytpye(_loc2_));
      }
      
      protected function getMyMoneyExt() : int
      {
         return 0;
      }
      
      protected function setMyMoney(param1:int) : void
      {
         setText(param1,"txtMyMoney");
      }
      
      protected function setNeedMoney(param1:int) : void
      {
         var _loc2_:TextField = this.getSpecRoot()["txtNeedMoney"];
         if(_loc2_ != null)
         {
            _loc2_.text = String(param1);
         }
      }
   }
}

