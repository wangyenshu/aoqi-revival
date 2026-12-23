// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.multipage
{
   import com.fairygui.Controller;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.dt.ClickMap;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.FGUILoader;
   
   public class LoadPageBase extends PageBase
   {
      
      protected var _baseClickHelper:ClickHelper;
      
      protected var _baseResPacker:ISetResPacker;
      
      public function LoadPageBase()
      {
         super();
      }
      
      override public function dispose() : void
      {
         this._baseClickHelper && this._baseClickHelper.dispose();
         this._baseResPacker = null;
         this._baseClickHelper = null;
         super.dispose();
      }
      
      override public function createView(param1:*, param2:*, param3:* = null, param4:* = null) : void
      {
         super.createView(param1,param2,param3,param4);
         if(_isFairyGUIRes)
         {
            FGUILoader.loadPackage(this.file,this.onLoadedFgui,param4);
         }
         else
         {
            LoadResUtil.getResInDomian(this.file,this.className,this.onLoadView,param4);
         }
      }
      
      private function onLoadView(param1:*) : void
      {
         _view = param1;
         this._baseClickHelper = new ClickHelper(_view);
         this._baseClickHelper.setStateButtonEnbale(false);
         if(_isFairyGUIRes)
         {
            this._baseResPacker = new SetGResPacker(_view);
         }
         else
         {
            this._baseResPacker = new SetResPacker(_view);
         }
         this.parseClickMap();
         this.initPage();
      }
      
      private function parseClickMap() : void
      {
         var _loc1_:Object = new Object();
         this.initClickMap(_loc1_);
         ClickMap.initS(this._baseClickHelper,_loc1_,this._baseResPacker);
      }
      
      private function onLoadedFgui() : void
      {
         var _loc1_:GComponent = FGUILoader.createObject(this.file,this.className).asCom;
         var _loc2_:Controller = _loc1_.getController("df");
         if(_loc2_ != null)
         {
            _loc2_.setSelectedIndex(1);
         }
         this.onLoadView(_loc1_);
      }
      
      protected function onInitedCall() : void
      {
         if(_isFairyGUIRes)
         {
            if(_view is GComponent)
            {
               _container.addChild(_view);
            }
            else
            {
               _container.addChild(new GObject(_view));
            }
         }
         else
         {
            _container.addChild(_view);
         }
         this.finishAddStage();
      }
      
      protected function finishAddStage() : void
      {
         visible = true;
      }
      
      protected function initComponents() : void
      {
      }
      
      protected function initPage() : void
      {
         this.initComponents();
         this.onInitedCall();
      }
      
      protected function get file() : String
      {
         return "";
      }
      
      protected function get className() : String
      {
         return "";
      }
      
      protected function regClickFunc(param1:*, param2:Function, param3:Boolean = false, param4:Array = null, param5:* = null) : PageBase
      {
         if(param1 is String)
         {
            if(param3)
            {
               this._baseClickHelper.regClickFuncWithTarget(param1,param2,param5,param4);
            }
            else
            {
               this._baseClickHelper.regClickFunc(param1,param2,param5,param4);
            }
         }
         else if(param3)
         {
            this._baseClickHelper.regRegexFuncWithTarget(param1,param2,param5,param4);
         }
         else
         {
            this._baseClickHelper.regRegexFunc(param1,param2,param5,param4);
         }
         return this;
      }
      
      protected function setText(param1:*, param2:*) : PageBase
      {
         return this.trySetRes("setText",arguments);
      }
      
      protected function setHtmlText(param1:*, param2:String) : PageBase
      {
         return this.trySetRes("setHtmlText",arguments);
      }
      
      protected function setHyperLinkText(param1:*, param2:*, param3:String) : PageBase
      {
         return this.trySetRes("setHyperLinkText",arguments);
      }
      
      protected function setVisible(param1:*, param2:Boolean = false) : PageBase
      {
         return this.trySetRes("setVisible",arguments);
      }
      
      protected function setFrame(param1:*, param2:Object) : PageBase
      {
         return this.trySetRes("setFrame",arguments);
      }
      
      protected function setArtNum(param1:*, param2:int, param3:Boolean = false, param4:Boolean = false) : PageBase
      {
         return this.trySetRes("setArtNum",arguments);
      }
      
      protected function setSize(param1:*, param2:Number, param3:Number) : PageBase
      {
         return this.trySetRes("setSize",arguments);
      }
      
      protected function setPos(param1:*, param2:Number, param3:Number) : PageBase
      {
         return this.trySetRes("setPos",arguments);
      }
      
      protected function setScale(param1:*, param2:Number, param3:Number) : PageBase
      {
         return this.trySetRes("setScale",arguments);
      }
      
      protected function setMouseState(param1:*, param2:Boolean = false, param3:Boolean = false) : PageBase
      {
         return this.trySetRes("setMouseState",arguments);
      }
      
      protected function setEnabled(param1:*, param2:*, param3:String = null, param4:Boolean = false) : PageBase
      {
         return this.trySetRes("setEnabled",arguments);
      }
      
      protected function setButtonMode(param1:*, param2:Boolean = false) : PageBase
      {
         return this.trySetRes("setButtonMode",arguments);
      }
      
      protected function setRotation(param1:*, param2:Number) : PageBase
      {
         return this.trySetRes("setRotation",arguments);
      }
      
      protected function setAlpha(param1:*, param2:Number) : PageBase
      {
         return this.trySetRes("setAlpha",arguments);
      }
      
      protected function setProperties(param1:*, param2:Object) : PageBase
      {
         return this.trySetRes("setProperties",arguments);
      }
      
      protected function setAsBitmap(param1:*) : PageBase
      {
         return this.trySetRes("setAsBitmap",arguments);
      }
      
      protected function setTips(param1:*, param2:String = null) : PageBase
      {
         return this.trySetRes("setTips",arguments);
      }
      
      protected function setAnything(param1:*, param2:Object, param3:Array = null) : PageBase
      {
         return this.trySetRes("setAnything",arguments);
      }
      
      protected function setTheChild(param1:*, param2:Object) : PageBase
      {
         return this.trySetRes("setTheChild",arguments);
      }
      
      protected function setByObj(param1:Object) : PageBase
      {
         return this.trySetRes("setByObj",arguments);
      }
      
      protected function initClickMap(param1:Object) : void
      {
      }
      
      protected function getChildEx(param1:*) : *
      {
         return this.getChild(param1);
      }
      
      protected function getChild(param1:*) : *
      {
         return this._baseResPacker.getChild(param1);
      }
      
      private function trySetRes(param1:String, param2:Array) : PageBase
      {
         (this._baseResPacker[param1] as Function).apply(this,param2);
         return this;
      }
      
      protected function setAddMaterialTips(param1:Boolean = false) : void
      {
         TipsHelper.addSingleConainerMaterialsTips(this._view,true,TipsHelper.DefaultNamePre,param1);
      }
      
      final protected function get iHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      final protected function get tHelper() : ITaskHelper
      {
         return ServiceContainer.getService(ITaskHelper);
      }
   }
}

