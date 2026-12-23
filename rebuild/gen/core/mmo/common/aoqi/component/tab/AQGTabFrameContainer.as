// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.aoqi.component.tab
{
   import com.adobe.utils.StringUtil;
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.GRichTextField;
   import com.fairygui.GTextField;
   import com.fairygui.RelationType;
   import com.fairygui.text.LinkButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   import mmo.common.DisplayUtil;
   import mmo.common.aoqi.core.AQGComponent;
   import mmo.common.aoqi.core.AQGPanel;
   import mmo.common.aoqi.core.AQGPanelSafe;
   import mmo.common.aoqi.helper.BasePanelChecker;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.common.redpoint.RedPointEvent;
   import mmo.common.redpoint.RedPointManager;
   import mmo.common.utils.dt.easyview.XList;
   import mmo.common.utils.dt.wrapper.DOWrapper;
   import mmo.common.utils.dt.wrapper.DOWrapperElement;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.globalfunctions.V2A;
   import mmo.play.globalfunctions.forSvc;
   import mmo.util.emulator.TabEmulator;

   public class AQGTabFrameContainer extends AQGPanelSafe
   {
      protected var _tabHost:NewTabHost;
      protected var _tab:TabEmulator;
      protected var _selectedTabId:int = -1;
      protected var _showingTabDefines:Vector.<AQTabDefine>;
      protected var _handleContent:AQTabHandleContent;
      protected var _clsNamePrefix:String;
      public function AQGTabFrameContainer(param1:*, param2:String = "")
      {
         super(param1,param2);
      }
      public function buildTab(param1:AQConstructTabsParams) : AQGTabFrameContainer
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
      final override protected function initBaseComponents() : void
      {
         
      }
      protected function initTabHost() : void
      {
         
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
      protected function getShowTabParams(param1:AQTabDefine) : Object
      {
         return null;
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
      final protected function useXList(param1:Boolean = true, param2:Function = null, param3:Function = null) : void
      {
         
      }
      public function get fileOwnerName() : String
      {
         return null;
      }
   }
}
