// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getDefinitionByName;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class CommonPanelBase extends Sprite
   {
      
      private static const CALL_BACK:String = "callBack";
      
      private static const ARG_ARRAY:String = "argArray";
      
      private static const THIS_ARG:String = "thisArg";
      
      private var _clsName:String;
      
      private var _urlName:String;
      
      private var _tempDomain:ApplicationDomain;
      
      private var _clickFuncDictionary:Dictionary = new Dictionary(true);
      
      private var _regexFuncDictionary:Dictionary = new Dictionary(true);
      
      public var panel:MovieClip;
      
      public function CommonPanelBase(param1:String, param2:String)
      {
         super();
         this._urlName = param1;
         this._clsName = param2;
      }
      
      public function showPanel() : void
      {
         if(ApplicationDomain.currentDomain.hasDefinition(this._clsName))
         {
            this.showPanelHandler();
         }
         else
         {
            ProgressFullSprite.show(false);
            ResScheduler.getResource(this._urlName,function(param1:*):void
            {
               ProgressFullSprite.close();
               showPanelHandler();
            });
         }
      }
      
      public function showTempPanel(param1:ApplicationDomain = null) : void
      {
         var tempDomain:ApplicationDomain = param1;
         this._tempDomain = tempDomain;
         if(this._tempDomain != null && this._tempDomain.hasDefinition(this._clsName))
         {
            this.showPanelHandler(true);
         }
         else
         {
            ProgressFullSprite.show(false);
            ResScheduler.getTempResource(this._urlName,function(param1:*, param2:ApplicationDomain):void
            {
               ProgressFullSprite.close();
               _tempDomain = param2;
               showPanelHandler(true);
            });
         }
      }
      
      public function showPanelByAlignType(param1:int = 4) : void
      {
         var alignType:int = param1;
         if(ApplicationDomain.currentDomain.hasDefinition(this._clsName))
         {
            this.showPanelHandler(false,alignType);
         }
         else
         {
            ProgressFullSprite.show(false);
            ResScheduler.getResource(this._urlName,function(param1:*):void
            {
               ProgressFullSprite.close();
               showPanelHandler(false,alignType);
            });
         }
      }
      
      public function showMineDomainPanel(param1:ApplicationDomain, param2:int = 4) : void
      {
         var tempDomain:ApplicationDomain = param1;
         var alignType:int = param2;
         this._tempDomain = tempDomain;
         if(this._tempDomain != null && this._tempDomain.hasDefinition(this._clsName))
         {
            this.showPanelHandler(true,alignType);
         }
         else
         {
            ProgressFullSprite.show(false);
            ResScheduler.getTempResource(this._urlName,function(param1:*, param2:ApplicationDomain):void
            {
               ProgressFullSprite.close();
               _tempDomain = param2;
               showPanelHandler(true,alignType);
            });
         }
      }
      
      public function showTempDomainPanel(param1:ApplicationDomain = null) : void
      {
         var tempDomain:ApplicationDomain = param1;
         this._tempDomain = tempDomain;
         if(this._tempDomain != null && this._tempDomain.hasDefinition(this._clsName))
         {
            this.showPanelHandler(true);
         }
         else
         {
            ProgressFullSprite.show(false);
            tempDomain = new ApplicationDomain();
            this._tempDomain = tempDomain;
            ResScheduler.getResource(this._urlName,function(param1:*):void
            {
               ProgressFullSprite.close();
               showPanelHandler(true);
            },"",null,null,ResPriority.NORMAL,true,this._tempDomain);
         }
      }
      
      public function regClickFunc(param1:String, param2:Function, param3:Array = null, param4:* = null) : void
      {
         this._clickFuncDictionary[param1] = {
            "callBack":param2,
            "argArray":param3,
            "thisArg":param4
         };
      }
      
      public function removeClickFunc(param1:String) : void
      {
         this._clickFuncDictionary[param1] = null;
         delete this._clickFuncDictionary[param1];
      }
      
      public function regRegexFunc(param1:*, param2:Function, param3:Array = null, param4:* = null) : void
      {
         this._regexFuncDictionary[param1] = {
            "callBack":param2,
            "argArray":param3,
            "thisArg":param4
         };
      }
      
      public function removeRegexFunc(param1:*) : void
      {
         this._regexFuncDictionary[param1] = null;
         delete this._regexFuncDictionary[param1];
      }
      
      public function closePanel(param1:Boolean = true) : void
      {
         this.removeListeners();
         ModalDialogManager.getInstance().removeModalDialog(this.panel);
         this._tempDomain = null;
         this.dispatchEvent(new CommonPanelEvent(CommonPanelEvent.CLOSE_PANEL));
      }
      
      public function get currentDomain() : ApplicationDomain
      {
         if(this._tempDomain != null && this._tempDomain.hasDefinition(this._clsName))
         {
            return this._tempDomain;
         }
         if(ApplicationDomain.currentDomain.hasDefinition(this._clsName))
         {
            return ApplicationDomain.currentDomain;
         }
         return null;
      }
      
      protected function initBeforeAddToStage() : void
      {
      }
      
      protected function initComponents() : void
      {
      }
      
      protected function initListeners() : void
      {
         this.panel.addEventListener(MouseEvent.CLICK,this.onClickPanel);
         this.panel.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.regClickFunc("btnClose",this.closePanel);
         this.regRegexFunc("btnArrow_*",this.onClickArrow);
         this.regRegexFunc("btnGetService_[A-z]+(_[0-9]+)*",this.onClickGetService);
         this.regRegexFunc("btnNewAct_[A-z]+(_[0-9]+)*",this.onClickNewAct);
      }
      
      protected function removeListeners() : void
      {
         this.panel.removeEventListener(MouseEvent.CLICK,this.onClickPanel);
         this.panel.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         this.disposeFuncDictionary(this._clickFuncDictionary);
         this.disposeFuncDictionary(this._regexFuncDictionary);
      }
      
      private function showPanelHandler(param1:Boolean = false, param2:int = 4) : void
      {
         var _loc3_:Class = null;
         if(param1)
         {
            _loc3_ = this._tempDomain.getDefinition(this._clsName) as Class;
         }
         else
         {
            _loc3_ = getDefinitionByName(this._clsName) as Class;
         }
         this.panel = new _loc3_() as MovieClip;
         this.initBeforeAddToStage();
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this.panel,param2);
         this.initComponents();
         this.initListeners();
         this.dispatchEvent(new CommonPanelEvent(CommonPanelEvent.SHOW_PANEL));
      }
      
      private function onClickPanel(param1:MouseEvent) : void
      {
         var _loc4_:Function = null;
         var _loc5_:Object = null;
         var _loc6_:* = undefined;
         var _loc7_:Array = null;
         var _loc2_:DisplayObject = param1.target as DisplayObject;
         var _loc3_:String = _loc2_.name;
         if(this._clickFuncDictionary.hasOwnProperty(_loc3_))
         {
            _loc5_ = this._clickFuncDictionary[_loc3_];
            _loc4_ = _loc5_[CALL_BACK];
            _loc4_.apply(_loc5_[THIS_ARG],_loc5_[ARG_ARRAY]);
         }
         else
         {
            for(_loc6_ in this._regexFuncDictionary)
            {
               if(Boolean(_loc3_.match(_loc6_)))
               {
                  _loc5_ = this._regexFuncDictionary[_loc6_];
                  _loc4_ = _loc5_[CALL_BACK];
                  _loc7_ = _loc5_[ARG_ARRAY];
                  if(_loc7_ != null)
                  {
                     _loc7_ = [_loc3_].concat(_loc7_);
                  }
                  else
                  {
                     _loc7_ = [_loc3_];
                  }
                  _loc4_.apply(_loc5_[THIS_ARG],_loc7_);
                  break;
               }
            }
         }
         this.dispatchEvent(new CommonPanelEvent(CommonPanelEvent.CLICK_PANEL,_loc2_));
      }
      
      private function onClickArrow(param1:String) : void
      {
         ModalDialogManager.getInstance().clearAll();
         var _loc2_:String = param1.split("_")[1];
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc3_.addGuideArrowByKey(_loc2_,true);
      }
      
      private function onClickGetService(param1:String) : void
      {
         var serviceName:String;
         var paramsArray:Array = null;
         var functionName:String = null;
         var targetName:String = param1;
         if(targetName.indexOf("_clearAll") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
            targetName = targetName.replace("_clearAll","");
         }
         paramsArray = targetName.split("_");
         serviceName = paramsArray[1];
         functionName = paramsArray[2];
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Function = param1[functionName] as Function;
            var _loc4_:Array = paramsArray.concat().splice(3,paramsArray.length - 1);
            _loc3_.apply(null,_loc4_);
         });
      }
      
      private function onClickNewAct(param1:String) : void
      {
         if(param1.indexOf("_clearAll") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
            param1 = param1.replace("_clearAll","");
         }
         var _loc2_:Array = param1.split("_");
         var _loc3_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc3_.loadAndInitNormalActivity(_loc2_[1],_loc2_[2]);
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeListeners();
      }
      
      private function disposeFuncDictionary(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         if(param1 != null)
         {
            for(_loc2_ in param1)
            {
               param1[_loc2_] = null;
               delete param1[_loc2_];
            }
            param1 = null;
         }
      }
   }
}

