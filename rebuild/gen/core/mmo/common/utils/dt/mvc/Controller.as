// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.mvc
{
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.core.AQDialog;
   import mmo.common.aoqi.core.AQGDialog;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.loader.CompactDomain;
   import mmo.loader.FGUILoader;
   import mmo.loader.SpineLoader;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.play.xpanel.XDialog;
   import mmo.play.xpanel.XPanel;
   
   public class Controller
   {
      
      protected static const STEP_1:Object = {};
      
      private var _urlFunc:Function;
      
      private var _clsFunc:Function;
      
      private var _dlgConstructor:*;
      
      private var _dlgType:Number;
      
      private var _domain:CompactDomain = null;
      
      protected const _iHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      protected var _panelCache:Dictionary = new Dictionary();
      
      public function Controller(param1:Function = null, param2:Function = null, param3:* = null, param4:Object = null, param5:Number = NaN)
      {
         super();
         this._urlFunc = param1;
         this._clsFunc = param2;
         this._dlgConstructor = param3;
         this._dlgType = param5;
         if(param4 == null || param4 === STEP_1)
         {
            return;
         }
         throw new Error("Invalid step.");
      }
      
      protected function showPanel(param1:*, param2:Function = null, param3:Function = null) : *
      {
         var _loc4_:* = undefined;
         if(param1 is Function)
         {
            _loc4_ = param1();
         }
         else
         {
            _loc4_ = new param1();
         }
         if(param3 != null)
         {
            param3(_loc4_);
         }
         if(_loc4_ is XPanel)
         {
            (_loc4_ as XPanel).addShowPanelEndFunc(param2);
            (_loc4_ as XPanel).showAutoPanelByDomain(this.getDomain());
         }
         else if(_loc4_ is AQPanel)
         {
            (_loc4_ as AQPanel).then(param2);
            (_loc4_ as AQPanel).show(this.getDomain());
         }
         else
         {
            if(!(_loc4_ is AQGPanel))
            {
               throw new Error("Not support panel type: " + getQualifiedClassName(_loc4_));
            }
            (_loc4_ as AQGPanel).then(param2);
            (_loc4_ as AQGPanel).regResourceCleanFunc(this.releaseResources);
            (_loc4_ as AQGPanel).show(NaN,this.getDomainC());
         }
         return _loc4_;
      }
      
      protected function showPanelUsingCache(param1:*, param2:* = null, param3:Function = null, param4:Function = null) : *
      {
         var flag:Boolean;
         var panel:* = undefined;
         var panelConstructor:* = param1;
         var key:* = param2;
         var onShow:Function = param3;
         var onInit:Function = param4;
         if(key == null)
         {
            if(panelConstructor is Function)
            {
               throw new Error("Key can not be null.");
            }
            key = panelConstructor;
         }
         flag = false;
         if((panel = this._panelCache[key]) != null)
         {
            if(onInit != null)
            {
               onInit(panel);
            }
            if(panel is XPanel)
            {
               (panel as XPanel).showFromCache();
            }
            else if(panel is AQPanel)
            {
               (panel as AQPanel).show(this.getDomain(),true);
            }
            else
            {
               if(!(panel is AQGPanel))
               {
                  throw new Error("Not support panel type: " + getQualifiedClassName(panel));
               }
               (panel as AQGPanel).show(NaN,this.getDomainC(),true);
            }
            if(onShow != null)
            {
               onShow();
            }
         }
         else
         {
            panel = this.showPanel(panelConstructor,function():*
            {
               if(_panelCache[key] == null)
               {
                  _panelCache[key] = panel;
               }
               if(onShow != null)
               {
                  onShow();
               }
               flag = true;
            },onInit);
            if(flag && this._panelCache[key] == null)
            {
               this._panelCache[key] = panel;
            }
         }
         return panel;
      }
      
      protected function showDialog(param1:*, param2:Object = null, param3:Function = null, param4:Function = null) : XDialog
      {
         var _loc5_:* = this.showDialogX(param1,param2,param3,param4);
         if(_loc5_ is XDialog)
         {
            return _loc5_;
         }
         return null;
      }
      
      protected function showDialogX(param1:*, param2:Object = null, param3:Function = null, param4:Function = null) : *
      {
         var _loc5_:* = this.getDialog(param1,param2);
         if(_loc5_ is XDialog)
         {
            (_loc5_ as XDialog).confirmFunc = param3;
            (_loc5_ as XDialog).closeCallback = param4;
            (_loc5_ as XDialog).showAutoPanelByDomain(this.getDomain());
         }
         else if(_loc5_ is AQDialog)
         {
            (_loc5_ as AQDialog).confirmFunc = param3;
            (_loc5_ as AQDialog).closeCallback = param4;
            (_loc5_ as AQDialog).show(this.getDomain());
         }
         else
         {
            if(!(_loc5_ is AQGDialog))
            {
               throw new Error("Not support dialog type: " + getQualifiedClassName(_loc5_));
            }
            (_loc5_ as AQGDialog).confirmFunc = param3;
            (_loc5_ as AQGDialog).closeCallback = param4;
            (_loc5_ as AQGDialog).show(this._dlgType,this.getDomainC());
         }
         return _loc5_;
      }
      
      protected function releaseResources() : void
      {
         if(this._domain != null)
         {
            this._domain.release();
         }
         this._domain = null;
         this._panelCache = new Dictionary();
      }
      
      protected function loadResP(param1:String, param2:String, param3:Function, param4:ApplicationDomain, param5:Boolean = true, param6:Boolean = true) : void
      {
         var _loc7_:String = param5 ? this.getUrl(param1) : param1;
         var _loc8_:String = param5 ? this.getCls(param2) : param2;
         LoadResUtil.loadRes(_loc7_,_loc8_,param3,param4,param6);
      }
      
      protected function loadResPC(param1:String, param2:String, param3:Function, param4:CompactDomain, param5:Boolean = true, param6:Boolean = true) : void
      {
         var callbackF:Function;
         var callbackFF:Function;
         var url:String = null;
         var cls:String = null;
         var fileName:String = param1;
         var className:String = param2;
         var callback:Function = param3;
         var domain:CompactDomain = param4;
         var simple:Boolean = param5;
         var lockScreen:Boolean = param6;
         var typeOld:int = 0;
         var typeFui:int = 1;
         var typeSpine:int = 2;
         var type:int = typeOld;
         url = simple ? this.getUrl(fileName) : fileName;
         if(url.lastIndexOf(".fui") == url.length - ".fui".length)
         {
            type = typeFui;
         }
         else
         {
            if(url.lastIndexOf(".spine") != url.length - ".spine".length)
            {
               this.loadResP(fileName,className,callback,domain.app(),simple,lockScreen);
               return;
            }
            type = typeSpine;
            url = url.replace(".spine","");
            className = fileName.replace(".spine","");
         }
         cls = simple ? this.getCls(className) : className;
         callbackF = function():*
         {
            if(callback.length == 0)
            {
               callback();
            }
            else
            {
               callback(domain.newObj(cls));
            }
         };
         if(domain != null && Boolean(domain.hasDefinition(cls)))
         {
            callbackF();
            return;
         }
         callbackFF = function():*
         {
            if(lockScreen)
            {
               ProgressFullSprite.close();
            }
            callbackF();
         };
         if(type == typeFui)
         {
            if(lockScreen)
            {
               ProgressFullSprite.show(false);
            }
            FGUILoader.loadPackage(url,callbackFF,domain);
         }
         else if(type == typeSpine)
         {
            if(lockScreen)
            {
               ProgressFullSprite.show(false);
            }
            SpineLoader.load(url).then(function():*
            {
               if(domain != null)
               {
                  domain.setSpineRef(url);
               }
               callbackFF();
            });
         }
      }
      
      public function loadRes(param1:String, param2:String, param3:Function, param4:Boolean = true, param5:Boolean = true, param6:Boolean = true) : void
      {
         var _loc7_:CompactDomain = param5 ? this.getDomainC() : this.getCurrentDomainC();
         this.loadResPC(param1,param2,param3,_loc7_,param4,param6);
      }
      
      public function getRes(param1:String, param2:Boolean = true, param3:Boolean = true) : *
      {
         var _loc4_:String = param2 ? this.getCls(param1) : param1;
         var _loc5_:CompactDomain = param3 ? this.getDomainC() : this.getCurrentDomainC();
         return _loc5_.newObj(_loc4_);
      }
      
      public function getResDef(param1:String, param2:Boolean = true, param3:Boolean = true) : Class
      {
         var _loc4_:String = param2 ? this.getCls(param1) : param1;
         var _loc5_:ApplicationDomain = param3 ? this.getDomain() : this.getCurrentDomain();
         return _loc5_.getDefinition(_loc4_) as Class;
      }
      
      protected function getCurrentDomain() : ApplicationDomain
      {
         return ApplicationDomain.currentDomain;
      }
      
      protected function getDomain() : ApplicationDomain
      {
         return this.getDomainC().app();
      }
      
      protected function getDomainC() : CompactDomain
      {
         if(this._domain == null)
         {
            this._domain = new CompactDomain(ApplicationDomainGetter.getTempDomain());
         }
         return this._domain;
      }
      
      private function getCurrentDomainC() : CompactDomain
      {
         if(this._domain == null)
         {
            this._domain = new CompactDomain(ApplicationDomain.currentDomain);
         }
         return this._domain;
      }
      
      private function getUrl(param1:String) : String
      {
         return (this._urlFunc as Function)(param1);
      }
      
      private function getCls(param1:String) : String
      {
         return (this._clsFunc as Function)(param1);
      }
      
      private function getDialog(param1:*, param2:Object) : *
      {
         if(this._dlgConstructor == null)
         {
            throw new Error("dlgConstructor is null");
         }
         if(this._dlgConstructor is Function)
         {
            return (this._dlgConstructor as Function)(param1,param2);
         }
         if(this._dlgConstructor is Class)
         {
            return new (this._dlgConstructor as Class)(param1,param2);
         }
         throw new Error("Invalid type of dlgConstructor: " + typeof this._dlgConstructor);
      }
   }
}

