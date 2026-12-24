// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.aoqi.component.tab
{
   import com.adobe.utils.StringUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.aoqi.core.AQGComponent;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQPanel;
   import mmo.common.aoqi.core.AQPanelSafe;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.redpoint.RedPointEvent;
   import mmo.common.redpoint.RedPointManager;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.globalfunctions.V2A;
   import mmo.play.globalfunctions.forSvc;

   public class AQTabFrameContainer extends AQPanelSafe
   {
      protected var _tabHost:NewTabHost;
      protected var _selectedTabId:int = -1;
      protected var _showingTabDefines:Vector.<AQTabDefine>;
      protected var _handleContent:AQTabHandleContent;
      protected var _clsNamePrefix:String;
      public function AQTabFrameContainer(param1:*, param2:String = "")
      {
         super(param1,param2);
      }
      public function buildTab(param1:AQConstructTabsParams) : AQTabFrameContainer
      {
         return null;
      }
      override protected function needDelayDisposeDomain() : Boolean
      {
         return false;
      }
      override protected function initComponents() : void
      {
         
      }
      protected function getScrollStyleObj() : Object
      {
         return null;
      }
      public function switchTabNow(param1:int) : void
      {
         
      }
      override protected function initClickMap(param1:Object) : void
      {
         
      }
      override protected function addListeners() : void
      {
         
      }
      protected function isTabRed(param1:AQTabDefine) : Boolean
      {
         return false;
      }
      protected function onTabChangedFun(param1:int) : void
      {
         
      }
      protected function onTabCheckFun(param1:int) : Boolean
      {
         return false;
      }
      override protected function removeListeners() : void
      {
         
      }
      override protected function onClickClose() : void
      {
         
      }
      final protected function prepareContextFuncMap(param1:Object) : void
      {
         
      }
   }
}
