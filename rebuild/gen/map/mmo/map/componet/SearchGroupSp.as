// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.componet
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.interfaces.map.MapEventDispatcher;
   import mmo.interfaces.map.MapServiceEvent;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.MapServiceUtil;
   import mmo.map.search.PetSearchPanel;
   import mmo.map.search.SceneSearchPanel;
   import mmo.util.component.tabhost.TabHost;
   import mmo.util.component.tabhost.TabHostEvent;
   
   public class SearchGroupSp extends Sprite
   {
      
      private var _res:Sprite;
      
      private var _petSearch:PetSearchPanel;
      
      private var _sceneSearch:SceneSearchPanel;
      
      private var _tabHost:TabHost;
      
      private var _btnRecentPlaces:SimpleButton;
      
      private var _tab:Sprite;
      
      private var _recentScenesPanel:RecentScenesPanel;
      
      public function SearchGroupSp()
      {
         super();
         this._res = MapServiceUtil.getInstance(MapServiceConfig.SEARCH_GROUP_CLS);
         this.addChild(this._res);
         this.init();
      }
      
      public function onAdd2Stage() : void
      {
      }
      
      public function onRemoveFromStage() : void
      {
         if(this._petSearch)
         {
            this._petSearch.dispose();
         }
         if(this._sceneSearch)
         {
            this._sceneSearch.dispose();
         }
         if(this._tabHost)
         {
            this._tabHost.removeEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChange);
            this._tabHost.removeEventListener(TabHostEvent.ON_CLICK_SAME_TAB,this.onClickSameTab);
         }
         this._btnRecentPlaces.removeEventListener(MouseEvent.CLICK,this.onClickRecentPlaces);
      }
      
      private function init() : void
      {
         this.initAboutSearch();
         this._recentScenesPanel = new RecentScenesPanel(this._res["spRecentScenes"]);
         this._recentScenesPanel.setVisible(false);
         this._recentScenesPanel.onCloseCallback = function():void
         {
            _recentScenesPanel.setVisible(false);
            _sceneSearch.hide(true);
            _petSearch.hide(true);
         };
         this.initListener();
      }
      
      private function initAboutSearch() : void
      {
         this._tab = this._res["tab"];
         this._tabHost = new TabHost(this._tab,2);
         var _loc1_:Sprite = this._res["petSearch"];
         this._petSearch = new PetSearchPanel(_loc1_,MapServiceConfig.SHOW_SERACH_PET_NUM,999,this._tabHost);
         var _loc2_:Sprite = this._res["sceneSearch"];
         this._sceneSearch = new SceneSearchPanel(_loc2_,MapServiceConfig.SHOW_SEARCH_PLACE_NUM,100,this._tabHost);
         this._btnRecentPlaces = this._res["btnRecentPlaces"];
         this._petSearch.hide(true);
         this._sceneSearch.hide(true);
      }
      
      private function initListener() : void
      {
         this._tabHost.addEventListener(TabHostEvent.ON_TAB_CHANGE,this.onTabChange);
         this._tabHost.addEventListener(TabHostEvent.ON_CLICK_SAME_TAB,this.onClickSameTab);
         this._btnRecentPlaces.addEventListener(MouseEvent.CLICK,this.onClickRecentPlaces);
      }
      
      private function hideTab() : void
      {
         this._tab.visible = false;
      }
      
      private function showTab() : void
      {
         this._tab.visible = true;
      }
      
      private function onClickRecentPlaces(param1:MouseEvent) : void
      {
         this._recentScenesPanel.setVisible(!this._recentScenesPanel.getVisible());
         this._sceneSearch.hide(true);
         this._petSearch.hide(true);
      }
      
      private function onClickSameTab(param1:TabHostEvent) : void
      {
         var _loc2_:int = int(this._tabHost.getSelected());
         if(_loc2_ == 0)
         {
            MapEventDispatcher.instance.dispatchEvent(new MapServiceEvent(MapServiceEvent.ON_PET_SEARCH_CLICK));
            if(this._petSearch.hadCloseTabPanel)
            {
               MapServiceUtil.addStatisticsByKey("petsearch");
               this._petSearch.show();
            }
            else
            {
               this._petSearch.hide(false);
            }
         }
         else
         {
            MapEventDispatcher.instance.dispatchEvent(new MapServiceEvent(MapServiceEvent.ON_SCENE_SEARCH_CLICK));
            if(this._sceneSearch.hadCloseTabPanel)
            {
               MapServiceUtil.addStatisticsByKey("scenesearch");
               this._sceneSearch.show();
            }
            else
            {
               this._sceneSearch.hide(false);
            }
         }
      }
      
      private function onTabChange(param1:TabHostEvent) : void
      {
         var _loc2_:int = int(this._tabHost.getSelected());
         if(_loc2_ == 0)
         {
            this._sceneSearch.hide(true);
            this._recentScenesPanel.setVisible(false);
            this._petSearch.show();
         }
         else
         {
            this._petSearch.hide(true);
            this._recentScenesPanel.setVisible(false);
            this._sceneSearch.show();
         }
      }
   }
}

