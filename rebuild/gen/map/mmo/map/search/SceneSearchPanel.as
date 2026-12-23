// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): a weekly scene the 2014 configuration does not know shows by its name (the live map threw).
package mmo.map.search
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.StyleSheet;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.team.ITeamService;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.map.config.MapServiceConfig;
   import mmo.map.panel.MapServiceUtil;
   import mmo.map.tips.TipsResourceReader;
   import mmo.util.component.page.PageComponentEvent;
   import mmo.util.component.tabhost.TabHost;
   
   public class SceneSearchPanel extends SearchPanelBase
   {
      
      private var tmpSceneNameArr:Array = [];
      
      private var _spWeeklyScene:Sprite;
      
      public function SceneSearchPanel(param1:Sprite, param2:int, param3:int, param4:TabHost = null)
      {
         super(param1,param2,param3,param4);
         this.initSpWeeklyScene();
      }
      
      private function initSpWeeklyScene() : void
      {
         var _loc4_:Sprite = null;
         var _loc5_:MovieClip = null;
         var _loc6_:Sprite = null;
         var _loc7_:TextField = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:Object = null;
         this._spWeeklyScene = panel["spWeeklyScene"];
         var _loc1_:int = int(TipsResourceReader.instance.newWeeklyScenes.length);
         var _loc2_:int = int(TipsResourceReader.instance.hotWeeklyScenes.length);
         var _loc3_:int = 0;
         while(_loc3_ < MapServiceConfig.MAX_WEEKLY_SCENE_NUM)
         {
            _loc4_ = this._spWeeklyScene["spWeekly_" + _loc3_];
            _loc4_.visible = _loc3_ < _loc1_ + _loc2_;
            _loc5_ = _loc4_["mcTag"];
            _loc6_ = _loc4_["info"];
            _loc4_.mouseChildren = false;
            _loc4_.buttonMode = true;
            _loc4_.mouseEnabled = _loc3_ < _loc1_ + _loc2_;
            if(_loc3_ >= _loc1_)
            {
               _loc5_.gotoAndStop(2);
            }
            else
            {
               _loc5_.gotoAndStop(1);
            }
            _loc7_ = _loc6_["info_sceneName"];
            if(_loc3_ < _loc1_)
            {
               _loc9_ = TipsResourceReader.instance.newWeeklyScenes[_loc3_];
               _loc10_ = SceneMatchData.instance.findSceneObjConfig(_loc9_);
               _loc8_ = _loc10_ != null ? _loc10_.desc : _loc9_;
               _loc7_.text = _loc8_;
            }
            else if(_loc3_ - _loc1_ < _loc2_)
            {
               _loc9_ = TipsResourceReader.instance.hotWeeklyScenes[_loc3_ - _loc1_];
               _loc8_ = SceneMatchData.instance.findSceneObjConfig(_loc9_) != null ? SceneMatchData.instance.findSceneObjConfig(_loc9_).desc : _loc9_;
               _loc7_.text = _loc8_;
            }
            _loc4_.addEventListener(MouseEvent.CLICK,this.onClickSpWeekly);
            _loc4_.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverFun);
            _loc4_.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutFun);
            _loc3_++;
         }
      }
      
      private function onClickSpWeekly(param1:MouseEvent) : void
      {
         var _loc4_:String = null;
         var _loc2_:int = int(String(param1.target.name).split("_")[1]);
         var _loc3_:int = int(TipsResourceReader.instance.newWeeklyScenes.length);
         if(_loc2_ < _loc3_)
         {
            _loc4_ = TipsResourceReader.instance.newWeeklyScenes[_loc2_];
         }
         else
         {
            _loc4_ = TipsResourceReader.instance.hotWeeklyScenes[_loc2_ - _loc3_];
         }
         MapServiceUtil.jumpScene(_loc4_);
      }
      
      override protected function getData(param1:Function) : void
      {
         var _loc2_:* = SceneMatchData.instance.getSceneMaps();
         this.onRresh(_loc2_,param1);
      }
      
      private function onRresh(param1:Array, param2:Function) : void
      {
         var _loc8_:Object = null;
         var _loc9_:int = 0;
         var _loc10_:Sprite = null;
         var _loc11_:TextField = null;
         var _loc3_:Array = [];
         this.tmpSceneNameArr = [];
         totalPageNum = int(Math.ceil(param1.length / perPageNum));
         totalPageNum = totalPageNum <= 0 ? 1 : totalPageNum;
         pagedataComponent.pagingDataPageComponent.updateTotalPage(totalPageNum);
         var _loc4_:int = int(pagedataComponent.pagingDataPageComponent.getCurrentPage);
         var _loc5_:int = (_loc4_ - 1) * perPageNum;
         var _loc6_:int = _loc4_ * perPageNum;
         var _loc7_:Array = param1.slice(_loc5_,_loc6_);
         for each(_loc8_ in _loc7_)
         {
            if(!(_loc8_.hasOwnProperty("offline") && _loc8_.offline))
            {
               _loc3_.push({
                  "info_sceneName":_loc8_.desc,
                  "info_name":_loc8_.name
               });
               this.tmpSceneNameArr.push(_loc8_.name);
            }
         }
         _loc9_ = 0;
         while(_loc9_ < this.tmpSceneNameArr.length)
         {
            _loc10_ = page["info" + _loc9_];
            _loc10_.mouseChildren = false;
            _loc10_.buttonMode = true;
            _loc10_.mouseEnabled = true;
            _loc11_ = page["info" + _loc9_]["info_name"];
            if(Boolean(ConfigReader.instance.debug) && this.tmpSceneNameArr.length <= MapServiceConfig.SHOW_SEARCH_PLACE_NUM / 2)
            {
               _loc11_.visible = true;
            }
            else
            {
               _loc11_.visible = false;
            }
            _loc10_.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverFun);
            _loc10_.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutFun);
            _loc9_++;
         }
         clickHelper.regRegexFunc("info*",this.onInfo);
         param2.apply(null,[_loc3_]);
      }
      
      private function onMouseOverFun(param1:MouseEvent) : void
      {
         DisplayUtil.applyAvatarGlow(DisplayObject(param1.target));
      }
      
      private function applyFilter(param1:DisplayObject, param2:Array) : void
      {
         var _loc3_:ColorMatrixFilter = new ColorMatrixFilter(param2);
         var _loc4_:Array = new Array();
         _loc4_.push(_loc3_);
         param1.filters = _loc4_;
      }
      
      private function onMouseOutFun(param1:MouseEvent) : void
      {
         DisplayUtil.clearFilters(DisplayObject(param1.target));
      }
      
      private function getStyleSheet() : StyleSheet
      {
         var _loc1_:StyleSheet = new StyleSheet();
         _loc1_.parseCSS("a{ font-family:\'宋体\';font-size:50px;}" + " a:link, a:visited {\tcolor:#435392;\ttext-decoration:none} a:hover {\tcolor:#435392;\ttext-decoration:underline} a:active{text-decoration:underline}");
         return _loc1_;
      }
      
      override protected function initListener() : void
      {
         super.initListener();
         page.addEventListener(TextEvent.LINK,this.onLink);
         if(pagedataComponent != null || pagedataComponent.pagingDataPageComponent != null)
         {
            pagedataComponent.pagingDataPageComponent.addEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
         }
      }
      
      private function onPageChange(param1:PageComponentEvent) : void
      {
         pagedataComponent.isOverlapCacheDatas = true;
      }
      
      private function onInfo(param1:String) : void
      {
         var _loc2_:ITeamService = ServiceContainer.instance.getService(ITeamService);
         var _loc3_:int = int(param1.substr(4));
         var _loc4_:String = this.tmpSceneNameArr[_loc3_];
         MapServiceUtil.jumpScene(_loc4_);
      }
      
      private function onLink(param1:TextEvent) : void
      {
         var _loc2_:* = param1.text;
         if(TipsResourceReader.instance.newWeeklyScenes.indexOf(_loc2_) != -1 || TipsResourceReader.instance.hotWeeklyScenes.indexOf(_loc2_) != -1)
         {
            HttpCollectClientLogService.collectBigData(29);
         }
         else
         {
            HttpCollectClientLogService.collectBigData(30);
         }
         MapServiceUtil.jumpScene(_loc2_);
      }
      
      override protected function onReset() : void
      {
         var _loc1_:Array = null;
         super.onReset();
         _loc1_ = SceneMatchData.instance.getSceneMaps();
         this.resetData(_loc1_);
      }
      
      override protected function search(param1:*) : void
      {
         var _loc2_:Array = null;
         if(pagedataComponent == null || pagedataComponent.pagingDataPageComponent == null)
         {
            return;
         }
         if(param1 == "")
         {
            _loc2_ = SceneMatchData.instance.getSceneMaps();
            this.resetData(_loc2_);
            mcSearch.gotoAndStop(1);
         }
         else
         {
            _loc2_ = SceneMatchData.instance.getSceneNamesByWords(param1);
            this.resetData(_loc2_);
            mcSearch.gotoAndStop(2);
         }
      }
      
      private function resetData(param1:Array) : void
      {
         var allscenes:Array = param1;
         pagedataComponent.isOverlapCacheDatas = true;
         pagedataComponent.pagingDataPageComponent.setCurrentPage(1);
         pagedataComponent.addGetPageDataByServerFunc(function(param1:Function):void
         {
            onRresh(allscenes,param1);
         });
         pagedataComponent.updateCurPageCommponents();
      }
      
      override public function dispose() : void
      {
         super.dispose();
         page.removeEventListener(TextEvent.LINK,this.onLink);
         if(pagedataComponent != null && pagedataComponent.pagingDataPageComponent != null)
         {
            pagedataComponent.pagingDataPageComponent.removeEventListener(PageComponentEvent.ON_PAGE_CHANGE,this.onPageChange);
         }
      }
   }
}

