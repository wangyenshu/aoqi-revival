// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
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
      protected static var STEP_1:Object;
      protected var _iHelper:IInteractHelper;
      protected var _panelCache:Dictionary;
      public function Controller(param1:Function = null, param2:Function = null, param3:* = null, param4:Object = null, param5:Number = NaN)
      {
         
      }
      protected function showPanel(param1:*, param2:Function = null, param3:Function = null) : *
      {
         return null;
      }
      protected function showPanelUsingCache(param1:*, param2:* = null, param3:Function = null, param4:Function = null) : *
      {
         return null;
      }
      protected function showDialog(param1:*, param2:Object = null, param3:Function = null, param4:Function = null) : XDialog
      {
         return null;
      }
      protected function showDialogX(param1:*, param2:Object = null, param3:Function = null, param4:Function = null) : *
      {
         return null;
      }
      protected function releaseResources() : void
      {
         
      }
      protected function loadResP(param1:String, param2:String, param3:Function, param4:ApplicationDomain, param5:Boolean = true, param6:Boolean = true) : void
      {
         
      }
      protected function loadResPC(param1:String, param2:String, param3:Function, param4:CompactDomain, param5:Boolean = true, param6:Boolean = true) : void
      {
         
      }
      public function loadRes(param1:String, param2:String, param3:Function, param4:Boolean = true, param5:Boolean = true, param6:Boolean = true) : void
      {
         
      }
      public function getRes(param1:String, param2:Boolean = true, param3:Boolean = true) : *
      {
         return null;
      }
      public function getResDef(param1:String, param2:Boolean = true, param3:Boolean = true) : Class
      {
         return null;
      }
      protected function getCurrentDomain() : ApplicationDomain
      {
         return null;
      }
      protected function getDomain() : ApplicationDomain
      {
         return null;
      }
      protected function getDomainC() : CompactDomain
      {
         return null;
      }
   }
}
