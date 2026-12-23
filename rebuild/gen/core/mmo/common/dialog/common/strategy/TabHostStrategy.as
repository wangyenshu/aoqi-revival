// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.strategy
{
   import mmo.util.component.tabhost.TabHost;
   import mmo.util.component.tabhost.TabHostEvent;
   
   public class TabHostStrategy extends DialogStrategy
   {
      
      private var _tabHost:TabHost;
      
      private var _tabsNum:int;
      
      private var _onTabChangedFun:Function;
      
      private var _defaultSelectedIdx:int;
      
      public function TabHostStrategy(param1:int, param2:Function, param3:int = 0)
      {
         super();
         this._tabsNum = param1;
         this._onTabChangedFun = param2;
         this._defaultSelectedIdx = param3;
      }
      
      override public function init(param1:*) : void
      {
         super.init(param1);
         this.initTabHost();
      }
      
      public function get tabHost() : TabHost
      {
         return this._tabHost;
      }
      
      private function initTabHost() : void
      {
         this._tabHost = new TabHost(res["spTabHost"],this._tabsNum);
         this._tabHost.addEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChanged);
         this._tabHost.setSelected(this._defaultSelectedIdx);
      }
      
      private function onTabChanged(param1:TabHostEvent) : void
      {
         if(this._onTabChangedFun != null)
         {
            if(this._onTabChangedFun.length == 1)
            {
               this._onTabChangedFun.apply(null,[this._tabHost.getSelected()]);
            }
            else
            {
               this._onTabChangedFun.apply();
            }
         }
      }
      
      private function disposeTabHost() : void
      {
         if(Boolean(this._tabHost))
         {
            this._tabHost.removeEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChanged);
            this._tabHost = null;
         }
      }
      
      override public function dispose() : void
      {
         this.disposeTabHost();
         super.dispose();
      }
   }
}

