// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.dialog.common.strategy.DialogStrategy;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   
   public class EasyInteractDialogBase extends InteractDialogBase
   {
      
      protected var _downloadServices:Array = [];
      
      protected var _strategies:Vector.<DialogStrategy> = new Vector.<DialogStrategy>();
      
      private var _clickMap:Object = new Object();
      
      private var _resSetFuns:ResSeriesOfSetChildFuns;
      
      public function EasyInteractDialogBase(param1:String, param2:String)
      {
         super(param1,param2,true);
         this.assignDownloadServices();
      }
      
      protected function assignDownloadServices() : void
      {
      }
      
      public function addStrategy(param1:DialogStrategy) : EasyInteractDialogBase
      {
         this._strategies.push(param1);
         if(Boolean(_res))
         {
            param1.init(this);
         }
         return this;
      }
      
      override public function showHelper(param1:MovieClip) : void
      {
         var res:MovieClip = param1;
         this._resSetFuns = this.getResSeriesOfSetFuns(res);
         this.downloadServices(function():void
         {
            afterDownloadServices(res);
         });
      }
      
      private function afterDownloadServices(param1:MovieClip) : void
      {
         super.showHelper(param1);
      }
      
      private function downloadServices(param1:Function) : void
      {
         var downloadServiceNum:int = 0;
         var semaphore:int = 0;
         var i:int = 0;
         var callback:Function = param1;
         var checkAllDownloaded:Function = function():void
         {
            ++semaphore;
            if(semaphore >= downloadServiceNum)
            {
               InteractUtil.applyCallback(callback);
            }
         };
         downloadServiceNum = int(this._downloadServices.length);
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
               ServiceContainer.tryGetService(this._downloadServices[i],function(param1:*, param2:Object):void
               {
                  _downloadServices[param2.index] = param1;
                  checkAllDownloaded();
               },null,{"index":i});
               i++;
            }
         }
      }
      
      final protected function get interactHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         this.initDialogStrategy();
         needAutoAddExtClick = true;
      }
      
      private function initDialogStrategy() : void
      {
         var _loc1_:DialogStrategy = null;
         for each(_loc1_ in this._strategies)
         {
            if(!_loc1_.inited)
            {
               _loc1_.init(this);
            }
         }
      }
      
      final protected function setTextField(param1:*, param2:*, param3:Sprite = null) : TextField
      {
         return this._resSetFuns.setTextField(param1,param2,param3);
      }
      
      final protected function setArtNum(param1:*, param2:int, param3:Sprite = null) : MovieClip
      {
         return this._resSetFuns.setArtNum(param1,param2,param3);
      }
      
      final protected function setMcFrame(param1:*, param2:Object, param3:Sprite = null) : MovieClip
      {
         return this._resSetFuns.setMcFrame(param1,param2,param3);
      }
      
      final protected function changeStateAndTipByCondition(param1:*, param2:Boolean, param3:String, param4:String = "", param5:Sprite = null) : *
      {
         return this._resSetFuns.changeStateAndTipByCondition(param1,param2,param3,param4,param5);
      }
      
      final protected function setMaterialTip(param1:*, param2:Sprite = null) : Sprite
      {
         return this._resSetFuns.setMaterialTip(param1,param2);
      }
      
      final protected function setNormalTips(param1:*, param2:String, param3:String, param4:Boolean = true, param5:Sprite = null) : InteractiveObject
      {
         return this._resSetFuns.setNormalTips(param1,param2,param3,param4,param5);
      }
      
      final protected function setButtonMode(param1:*, param2:Boolean, param3:Sprite = null) : Sprite
      {
         return this._resSetFuns.setButtonMode(param1,param2,param3);
      }
      
      final protected function setMouseEnable(param1:*, param2:Boolean, param3:Sprite = null) : InteractiveObject
      {
         return this._resSetFuns.setMouseEnable(param1,param2,param3);
      }
      
      final protected function setMouseChildrenEnable(param1:*, param2:Boolean, param3:Sprite = null) : DisplayObjectContainer
      {
         return this._resSetFuns.setMouseChildrenEnable(param1,param2,param3);
      }
      
      final protected function setDisplayObjVisible(param1:*, param2:Boolean, param3:Sprite = null) : DisplayObject
      {
         return this._resSetFuns.setDisplayObjVisible(param1,param2,param3);
      }
      
      final protected function setHyperLinkText(param1:*, param2:String, param3:*, param4:Sprite = null) : TextField
      {
         return this._resSetFuns.setHyperLinkText(param1,param2,param3,param4);
      }
      
      final protected function setLocation(param1:*, param2:Number, param3:Number, param4:Sprite = null) : DisplayObject
      {
         return this._resSetFuns.setLocation(param1,param2,param3,param4);
      }
      
      final protected function findChildByName(param1:*, param2:Sprite = null) : *
      {
         return this._resSetFuns.findChildByName(param1,param2);
      }
      
      final protected function getResSeriesOfSetFuns(param1:DisplayObjectContainer) : ResSeriesOfSetChildFuns
      {
         return new ResSeriesOfSetChildFuns(param1);
      }
      
      override protected function initClickHelper() : void
      {
         var _loc1_:String = null;
         var _loc2_:Function = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         super.initClickHelper();
         this.initClickMap(this._clickMap);
         for(_loc1_ in this._clickMap)
         {
            _loc2_ = this._clickMap[_loc1_];
            _loc3_ = _loc1_;
            if(_loc2_ != null)
            {
               _loc4_ = null;
               if(_loc1_.length > 0 && _loc1_.charAt(0) == "~")
               {
                  _loc5_ = _loc1_.indexOf("~",1);
                  if(_loc5_ != -1)
                  {
                     _loc4_ = _loc1_.substring(1,_loc5_);
                     _loc3_ = _loc1_.substring(_loc5_ + 1);
                  }
               }
               if(_loc4_ != null)
               {
                  this.regClickHelperByFlag(_loc4_,_loc3_,_loc2_);
               }
               else if(_loc2_.length != 0)
               {
                  _clickHelper.regRegexFunc(_loc3_,_loc2_);
               }
               else
               {
                  _clickHelper.regClickFunc(_loc3_,_loc2_);
               }
            }
         }
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      private function regClickHelperByFlag(param1:String, param2:String, param3:Function) : void
      {
         var flag:String = param1;
         var buttonName:String = param2;
         var func:Function = param3;
         switch(flag)
         {
            case "_":
               _clickHelper.regClickFunc(buttonName,func);
               break;
            case "I":
               _clickHelper.regRegexFunc(buttonName,function(param1:String):*
               {
                  func(param1.split("_")[1]);
               });
               break;
            case "N":
               _clickHelper.regRegexFunc(buttonName,func);
               break;
            case "T":
               _clickHelper.regClickFuncWithTarget(buttonName,func);
               break;
            case "NI":
               _clickHelper.regClickFuncWithTarget(buttonName,function(param1:SimpleButton):*
               {
                  func(buttonName,param1.parent.name.split("_")[1]);
               });
               break;
            case "II":
               _clickHelper.regRegexFuncWithTarget(buttonName,function(param1:SimpleButton):*
               {
                  func(param1.name.split("_")[1],param1.parent.name.split("_")[1]);
               });
               break;
            default:
               throw new Error("Not support flag \"" + flag + "\"");
         }
      }
      
      override public function dispose() : void
      {
         var _loc1_:DialogStrategy = null;
         this._clickMap = null;
         for each(_loc1_ in this._strategies)
         {
            _loc1_.dispose();
         }
         super.dispose();
      }
   }
}

